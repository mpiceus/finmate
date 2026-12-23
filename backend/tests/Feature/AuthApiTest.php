<?php

namespace Tests\Feature;

use App\Contracts\DefaultCategoryProvisioner;
use App\Contracts\GoogleIdTokenVerifier;
use App\Data\GoogleIdentity;
use App\Exceptions\InvalidGoogleToken;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Routing\Middleware\ThrottleRequests;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use RuntimeException;
use Tests\TestCase;

class AuthApiTest extends TestCase
{
    use DatabaseTransactions;

    protected function setUp(): void
    {
        parent::setUp();
        $this->withoutMiddleware(ThrottleRequests::class);
    }

    public function test_register_creates_user_cash_categories_and_token_atomically(): void
    {
        $response = $this->postJson('/api/v1/auth/register', [
            'full_name' => ' Nguyễn Văn A ',
            'email' => 'USER@Example.com',
            'password' => 'StrongPass123!',
            'password_confirmation' => 'StrongPass123!',
        ]);

        $response->assertCreated()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.user.full_name', 'Nguyễn Văn A')
            ->assertJsonPath('data.user.email', 'user@example.com')
            ->assertJsonPath('data.user.has_password', true)
            ->assertJsonPath('data.token_type', 'Bearer')
            ->assertJsonStructure(['data' => ['user' => ['user_id', 'full_name', 'email', 'created_at', 'updated_at'], 'token', 'token_type']])
            ->assertJsonMissingPath('data.user.password_hash')
            ->assertJsonMissingPath('data.user.google_id');

        $user = User::query()->where('email', 'user@example.com')->firstOrFail();
        $this->assertTrue(Hash::check('StrongPass123!', $user->password_hash));
        $this->assertNotSame('StrongPass123!', $user->password_hash);
        $this->assertDatabaseCount('users', 1);
        $this->assertDatabaseHas('accounts', [
            'user_id' => $user->user_id,
            'account_name' => 'Tiền mặt',
            'account_type' => 'CASH',
            'initial_balance' => '0.00',
            'status' => 'ACTIVE',
        ]);
        $this->assertSame(1, DB::table('accounts')->where('user_id', $user->user_id)->where('account_type', 'CASH')->count());
        $this->assertSame(57, DB::table('categories')->where('user_id', $user->user_id)->count());
        $this->assertSame(57, DB::table('categories')->where('user_id', $user->user_id)->whereNull('need_type')->count());
        $this->assertDatabaseHas('categories', ['user_id' => $user->user_id, 'category_name' => 'Thu nhập', 'category_type' => 'INCOME', 'parent_category_id' => null]);
        $this->assertDatabaseCount('personal_access_tokens', 1);
    }

    public function test_register_validation_and_duplicate_email_return_422_json(): void
    {
        User::factory()->create(['email' => 'used@example.com']);

        $this->postJson('/api/v1/auth/register', [
            'full_name' => '',
            'email' => 'USED@EXAMPLE.COM',
            'password' => 'short',
            'password_confirmation' => 'different',
        ])->assertUnprocessable()
            ->assertJsonPath('success', false)
            ->assertJsonValidationErrors(['full_name', 'email', 'password']);
    }

    public function test_login_me_and_logout_use_only_current_bearer_token(): void
    {
        $user = User::factory()->create(['email' => 'login@example.com', 'password_hash' => 'StrongPass123!']);

        $login = $this->postJson('/api/v1/auth/login', ['email' => 'LOGIN@example.com', 'password' => 'StrongPass123!'])
            ->assertOk()
            ->assertJsonPath('data.user.user_id', $user->user_id);
        $login->assertJsonPath('data.user.has_password', true);
        $token = $login->json('data.token');

        $this->withToken($token)->getJson('/api/v1/auth/me')
            ->assertOk()
            ->assertJsonPath('data.user.email', 'login@example.com')
            ->assertJsonPath('data.user.has_password', true)
            ->assertJsonMissingPath('data.user.password_hash');

        $this->withToken($token)->postJson('/api/v1/auth/logout')->assertNoContent();
        $this->assertDatabaseCount('personal_access_tokens', 0);

        // Laravel's test client reuses the application between requests. Clear
        // the resolved request guard so this call behaves like a new HTTP request.
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/auth/me')->assertUnauthorized()->assertJsonPath('success', false);
    }

    public function test_wrong_password_google_only_account_and_unknown_email_share_401_response(): void
    {
        User::factory()->create(['email' => 'password@example.com', 'password_hash' => 'CorrectPass123!']);
        User::factory()->create(['email' => 'google@example.com', 'password_hash' => null, 'google_id' => 'google-sub']);

        foreach ([
            ['email' => 'password@example.com', 'password' => 'wrong'],
            ['email' => 'google@example.com', 'password' => 'anything'],
            ['email' => 'missing@example.com', 'password' => 'anything'],
        ] as $credentials) {
            $this->postJson('/api/v1/auth/login', $credentials)
                ->assertUnauthorized()
                ->assertExactJson(['success' => false, 'message' => 'Thông tin đăng nhập không chính xác']);
        }
    }

    public function test_google_login_creates_once_and_never_stores_id_token(): void
    {
        $this->fakeGoogleIdentity(new GoogleIdentity('subject-123', 'newgoogle@example.com', 'Google User'));

        $first = $this->postJson('/api/v1/auth/google', ['id_token' => 'signed-id-token'])
            ->assertOk()->assertJsonPath('data.user.has_password', false);
        $this->assertDatabaseCount('users', 1);
        $this->assertDatabaseCount('personal_access_tokens', 1);
        $this->assertDatabaseCount('accounts', 1);
        $this->assertDatabaseCount('categories', 57);
        $second = $this->postJson('/api/v1/auth/google', ['id_token' => 'signed-id-token'])
            ->assertOk()->assertJsonPath('data.user.has_password', false);

        $this->assertSame($first->json('data.user.user_id'), $second->json('data.user.user_id'));
        $this->assertDatabaseHas('users', ['email' => 'newgoogle@example.com', 'google_id' => 'subject-123', 'password_hash' => null]);
        $userId = $first->json('data.user.user_id');
        $this->assertSame(1, DB::table('accounts')->where('user_id', $userId)->where('account_type', 'CASH')->count());
        $this->assertSame(57, DB::table('categories')->where('user_id', $userId)->count());
        $this->assertSame(0, DB::table('users')->where('password_hash', 'signed-id-token')->count());
        $this->assertDatabaseCount('users', 1);
        $this->assertDatabaseCount('personal_access_tokens', 2);
    }

    public function test_google_login_for_linked_password_account_keeps_password_capability(): void
    {
        $user = User::factory()->create([
            'email' => 'linked@example.com',
            'password_hash' => 'StrongPass123!',
            'google_id' => 'linked-subject',
        ]);
        $this->fakeGoogleIdentity(new GoogleIdentity('linked-subject', 'linked@example.com', 'Linked User'));

        $this->postJson('/api/v1/auth/google', ['id_token' => 'signed-id-token'])
            ->assertOk()
            ->assertJsonPath('data.user.user_id', $user->user_id)
            ->assertJsonPath('data.user.has_password', true)
            ->assertJsonMissingPath('data.user.password_hash');
    }

    public function test_google_email_collision_returns_409_without_auto_linking(): void
    {
        $user = User::factory()->create(['email' => 'collision@example.com', 'google_id' => null]);
        $this->fakeGoogleIdentity(new GoogleIdentity('new-subject', 'collision@example.com', 'Collision'));

        $this->postJson('/api/v1/auth/google', ['id_token' => 'valid-token'])
            ->assertConflict()
            ->assertJsonPath('success', false);

        $this->assertNull($user->fresh()->google_id);
        $this->assertDatabaseCount('personal_access_tokens', 0);
    }

    public function test_invalid_google_token_returns_401_and_creates_nothing(): void
    {
        $this->app->instance(GoogleIdTokenVerifier::class, new class implements GoogleIdTokenVerifier
        {
            public function verify(string $idToken): GoogleIdentity
            {
                throw new InvalidGoogleToken('Invalid Google ID token.');
            }
        });

        $this->postJson('/api/v1/auth/google', ['id_token' => 'invalid'])
            ->assertUnauthorized()
            ->assertExactJson(['success' => false, 'message' => 'Invalid Google ID token.']);
        $this->assertDatabaseCount('users', 0);
        $this->assertDatabaseCount('accounts', 0);
        $this->assertDatabaseCount('personal_access_tokens', 0);
    }

    public function test_google_login_requires_an_id_token(): void
    {
        $this->postJson('/api/v1/auth/google', [])
            ->assertUnprocessable()
            ->assertJsonPath('success', false)
            ->assertJsonValidationErrors(['id_token']);
    }

    public function test_bearer_token_can_only_return_its_own_user(): void
    {
        $owner = User::factory()->create(['email' => 'owner@example.com']);
        $other = User::factory()->create(['email' => 'other@example.com']);
        $token = $owner->createToken('test')->plainTextToken;

        $this->withToken($token)->getJson('/api/v1/auth/me')
            ->assertOk()
            ->assertJsonPath('data.user.user_id', $owner->user_id)
            ->assertJsonMissing(['email' => $other->email]);

        $this->app['auth']->forgetGuards();
        $this->withToken('invalid-bearer-token')->getJson('/api/v1/auth/me')
            ->assertUnauthorized()
            ->assertJsonPath('success', false);
    }

    public function test_provisioning_failure_rolls_back_user_and_cash(): void
    {
        $this->app->instance(DefaultCategoryProvisioner::class, new class implements DefaultCategoryProvisioner
        {
            public function provision(User $user): void
            {
                throw new RuntimeException('Simulated provisioning failure.');
            }
        });

        $this->postJson('/api/v1/auth/register', [
            'full_name' => 'Rollback User',
            'email' => 'rollback@example.com',
            'password' => 'StrongPass123!',
            'password_confirmation' => 'StrongPass123!',
        ])->assertInternalServerError()->assertExactJson(['success' => false, 'message' => 'Internal server error.']);

        $this->assertDatabaseMissing('users', ['email' => 'rollback@example.com']);
        $this->assertDatabaseCount('accounts', 0);
        $this->assertDatabaseCount('categories', 0);
        $this->assertDatabaseCount('personal_access_tokens', 0);
    }

    public function test_private_route_and_wrong_http_methods_return_consistent_errors(): void
    {
        $this->getJson('/api/v1/auth/me')->assertUnauthorized()->assertJsonPath('success', false);
        $this->getJson('/api/v1/auth/register')->assertStatus(405)->assertExactJson(['success' => false, 'message' => 'Method not allowed.']);
        $this->getJson('/api/v1/not-found')->assertNotFound()->assertExactJson(['success' => false, 'message' => 'Resource not found.']);
    }

    public function test_tc_it_aut_017(): void
    {
        User::factory()->create(['email' => 'login@example.com', 'password_hash' => 'FinMate123!']);
        $before = DB::table('personal_access_tokens')->count();
        $this->postJson('/api/v1/auth/login', ['email' => 'login@example.com', 'password' => 'Wrong123'])->assertUnauthorized();
        $this->assertDatabaseCount('personal_access_tokens', $before);
    }

    public function test_tc_it_aut_018(): void
    {
        User::factory()->create(['email' => 'login@example.com']);
        $before = DB::table('personal_access_tokens')->count();
        $this->postJson('/api/v1/auth/login', ['email' => 'absent@example.com', 'password' => 'FinMate123!'])->assertUnauthorized();
        $this->assertDatabaseCount('personal_access_tokens', $before);
    }

    public function test_tc_it_aut_019(): void
    {
        User::factory()->create(['email' => 'login@example.com']);
        $this->postJson('/api/v1/auth/login', ['email' => 'login@example.com', 'password' => 12345678])
            ->assertUnprocessable()->assertJsonValidationErrors('password');
    }

    public function test_tc_it_aut_029(): void
    {
        $a = User::factory()->create();
        $b = User::factory()->create();
        $a1 = $a->createToken('a1');
        $a2 = $a->createToken('a2');
        $b1 = $b->createToken('b1');
        $this->withToken($a1->plainTextToken)->postJson('/api/v1/auth/logout')->assertNoContent();
        foreach ([[$a2, $a], [$b1, $b]] as [$token, $user]) {
            $this->app['auth']->forgetGuards();
            $this->withToken($token->plainTextToken)->getJson('/api/v1/auth/me')
                ->assertOk()->assertJsonPath('data.user.user_id', $user->user_id);
        }
    }

    public function test_tc_it_aut_030(): void
    {
        $user = User::factory()->create(['password_hash' => 'FinMate123!']);
        $old = $user->createToken('old')->plainTextToken;
        $this->withToken($old)->postJson('/api/v1/auth/logout')->assertNoContent();
        $this->app['auth']->forgetGuards();
        $new = $this->postJson('/api/v1/auth/login', ['email' => $user->email, 'password' => 'FinMate123!'])
            ->assertOk()->json('data.token');
        $this->app['auth']->forgetGuards();
        $this->withToken($new)->getJson('/api/v1/auth/me')->assertOk()->assertJsonPath('data.user.user_id', $user->user_id);
        $this->app['auth']->forgetGuards();
        $this->withToken($old)->getJson('/api/v1/auth/me')->assertUnauthorized();
    }

    public function test_tc_it_aut_015(): void
    {
        $this->postJson('/api/v1/auth/google', ['id_token' => str_repeat('x', 8193)])
            ->assertUnprocessable()->assertJsonValidationErrors('id_token');
        $this->assertDatabaseCount('users', 0);
        $this->assertDatabaseCount('personal_access_tokens', 0);
    }

    public function test_tc_it_aut_049(): void
    {
        $this->postJson('/api/v1/auth/google', ['id_token' => ''])
            ->assertUnprocessable()->assertJsonValidationErrors('id_token');
        $this->assertDatabaseCount('users', 0);
        $this->assertDatabaseCount('personal_access_tokens', 0);
    }

    public function test_tc_it_aut_050(): void
    {
        $this->postJson('/api/v1/auth/google', ['id_token' => 123])
            ->assertUnprocessable()->assertJsonValidationErrors('id_token');
        $this->assertDatabaseCount('users', 0);
        $this->assertDatabaseCount('personal_access_tokens', 0);
    }

    public function test_tc_it_aut_071(): void
    {
        $verifier = \Mockery::mock(GoogleIdTokenVerifier::class);
        $verifier->shouldReceive('verify')->once()->with(str_repeat('x', 8192))
            ->andReturn(new GoogleIdentity('boundary-subject', 'boundary@example.com', 'Boundary User'));
        $this->app->instance(GoogleIdTokenVerifier::class, $verifier);
        $this->postJson('/api/v1/auth/google', ['id_token' => str_repeat('x', 8192)])
            ->assertOk()->assertJsonPath('data.user.email', 'boundary@example.com');
    }

    public function test_tc_it_aut_058(): void
    {
        User::factory()->create(['email' => 'google@example.com', 'password_hash' => null, 'google_id' => 'google-sub']);
        $before = DB::table('personal_access_tokens')->count();
        $this->postJson('/api/v1/auth/login', ['email' => 'google@example.com', 'password' => 'FinMate123!'])
            ->assertUnauthorized();
        $this->assertDatabaseCount('personal_access_tokens', $before);
    }

    private function fakeGoogleIdentity(GoogleIdentity $identity): void
    {
        $this->app->instance(GoogleIdTokenVerifier::class, new class($identity) implements GoogleIdTokenVerifier
        {
            public function __construct(private readonly GoogleIdentity $identity) {}

            public function verify(string $idToken): GoogleIdentity
            {
                return $this->identity;
            }
        });
    }
}
