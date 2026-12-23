<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class UserProfileApiTest extends TestCase
{
    use DatabaseTransactions;

    public function test_user_can_get_own_profile_from_canonical_and_auth_alias_routes(): void
    {
        $user = User::factory()->create(['email' => 'profile@example.com']);
        $other = User::factory()->create(['email' => 'other@example.com']);
        $token = $user->createToken('test')->plainTextToken;

        foreach (['/api/v1/users/me', '/api/v1/auth/me'] as $uri) {
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->getJson($uri)
                ->assertOk()
                ->assertJsonPath('success', true)
                ->assertJsonPath('data.user.user_id', $user->user_id)
                ->assertJsonPath('data.user.email', 'profile@example.com')
                ->assertJsonPath('data.user.has_password', true)
                ->assertJsonMissing(['email' => $other->email])
                ->assertJsonMissingPath('data.user.password_hash')
                ->assertJsonMissingPath('data.user.google_id');
        }
    }

    public function test_user_can_patch_only_own_full_name(): void
    {
        $user = User::factory()->create(['full_name' => 'Old Name']);
        $other = User::factory()->create(['full_name' => 'Other User']);
        $token = $user->createToken('test')->plainTextToken;

        $this->withToken($token)->patchJson('/api/v1/users/me', ['full_name' => '  New Name  '])
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.user.user_id', $user->user_id)
            ->assertJsonPath('data.user.full_name', 'New Name');

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/users/me')->assertOk()->assertJsonPath('data.user.full_name', 'New Name');
        $this->assertSame('New Name', $user->fresh()->full_name);
        $this->assertSame('Other User', $other->fresh()->full_name);
    }

    public function test_profile_validation_rejects_invalid_name_and_protected_fields(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->plainTextToken;

        $this->withToken($token)->patchJson('/api/v1/users/me', [
            'full_name' => '   ',
            'email' => 'changed@example.com',
            'user_id' => 999,
            'google_id' => 'attacker-subject',
            'password_hash' => 'plaintext',
            'created_at' => now()->toISOString(),
            'updated_at' => now()->toISOString(),
        ])->assertUnprocessable()
            ->assertJsonPath('success', false)
            ->assertJsonValidationErrors([
                'full_name',
                'email',
                'user_id',
                'google_id',
                'password_hash',
                'created_at',
                'updated_at',
            ]);

        $fresh = $user->fresh();
        $this->assertSame($user->full_name, $fresh->full_name);
        $this->assertSame($user->email, $fresh->email);
        $this->assertSame($user->google_id, $fresh->google_id);
        $this->assertSame($user->password_hash, $fresh->password_hash);
    }

    public function test_tc_it_aut_022(): void
    {
        $user = User::factory()->create();
        $this->withToken($user->createToken('test')->plainTextToken)
            ->patchJson('/api/v1/users/me', ['email' => 'changed@example.com'])
            ->assertUnprocessable()->assertJsonValidationErrors('email');
        $this->assertSame($user->email, $user->fresh()->email);
    }

    public function test_tc_it_aut_023(): void
    {
        $a = User::factory()->create(['full_name' => 'Old Name']);
        $b = User::factory()->create(['full_name' => 'Other User']);
        $this->withToken($a->createToken('test')->plainTextToken)
            ->patchJson('/api/v1/users/me', ['user_id' => $b->user_id, 'full_name' => 'New Name'])
            ->assertUnprocessable()->assertJsonValidationErrors('user_id');
        $this->assertSame('Old Name', $a->fresh()->full_name);
        $this->assertSame('Other User', $b->fresh()->full_name);
    }

    public function test_tc_it_aut_024(): void
    {
        $user = User::factory()->create(['password_hash' => 'FinMate123!']);
        $this->withToken($user->createToken('test')->plainTextToken)
            ->patchJson('/api/v1/users/me/password', [
                'current_password' => 'FinMate123!',
                'password' => 'NewPassword456!',
                'password_confirmation' => 'NewPassword456!',
            ])->assertOk();
        $this->app['auth']->forgetGuards();
        $this->postJson('/api/v1/auth/login', ['email' => $user->email, 'password' => 'NewPassword456!'])->assertOk();
        $this->app['auth']->forgetGuards();
        $this->postJson('/api/v1/auth/login', ['email' => $user->email, 'password' => 'FinMate123!'])->assertUnauthorized();
    }

    public function test_profile_routes_require_a_valid_bearer_token(): void
    {
        $this->getJson('/api/v1/users/me')
            ->assertUnauthorized()
            ->assertExactJson(['success' => false, 'message' => 'Unauthenticated.']);

        $this->patchJson('/api/v1/users/me', ['full_name' => 'No Access'])
            ->assertUnauthorized()
            ->assertExactJson(['success' => false, 'message' => 'Unauthenticated.']);

        $this->withToken('invalid-token')->getJson('/api/v1/users/me')
            ->assertUnauthorized();
    }

    public function test_user_can_change_password_and_other_sessions_are_revoked(): void
    {
        $user = User::factory()->create(['password_hash' => 'OldPassword123!']);
        $current = $user->createToken('current');
        $other = $user->createToken('other');

        $this->withToken($current->plainTextToken)->patchJson('/api/v1/users/me/password', [
            'current_password' => 'OldPassword123!',
            'password' => 'NewPassword456!',
            'password_confirmation' => 'NewPassword456!',
        ])->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.user.user_id', $user->user_id)
            ->assertJsonMissingPath('data.user.password_hash');

        $this->assertTrue(Hash::check('NewPassword456!', $user->fresh()->password_hash));
        $this->assertDatabaseHas('personal_access_tokens', ['id' => $current->accessToken->getKey()]);
        $this->assertDatabaseMissing('personal_access_tokens', ['id' => $other->accessToken->getKey()]);
    }

    public function test_password_capability_reflects_the_account_even_when_google_is_linked(): void
    {
        $linked = User::factory()->create(['password_hash' => 'OldPassword123!', 'google_id' => 'linked-subject']);
        $googleOnly = User::factory()->create(['password_hash' => null, 'google_id' => 'google-only-subject']);

        foreach ([[$linked, true], [$googleOnly, false]] as [$user, $hasPassword]) {
            $this->app['auth']->forgetGuards();
            $this->withToken($user->createToken('test')->plainTextToken)
                ->getJson('/api/v1/users/me')
                ->assertOk()
                ->assertJsonPath('data.user.has_password', $hasPassword)
                ->assertJsonMissingPath('data.user.password_hash');
        }

        $this->app['auth']->forgetGuards();
        $this->withToken($linked->createToken('change')->plainTextToken)
            ->patchJson('/api/v1/users/me/password', [
                'current_password' => 'OldPassword123!',
                'password' => 'NewPassword456!',
                'password_confirmation' => 'NewPassword456!',
            ])->assertOk()->assertJsonPath('data.user.has_password', true);

        $this->app['auth']->forgetGuards();
        $this->withToken($googleOnly->createToken('change')->plainTextToken)
            ->patchJson('/api/v1/users/me/password', [
                'current_password' => 'anything',
                'password' => 'NewPassword456!',
                'password_confirmation' => 'NewPassword456!',
            ])->assertUnprocessable()->assertJsonValidationErrors('current_password');
        $this->assertNull($googleOnly->fresh()->password_hash);
    }

    public function test_password_change_rejects_wrong_current_password_and_invalid_confirmation(): void
    {
        $user = User::factory()->create(['password_hash' => 'OldPassword123!']);
        $token = $user->createToken('test')->plainTextToken;

        $this->withToken($token)->patchJson('/api/v1/users/me/password', [
            'current_password' => 'WrongPassword123!',
            'password' => 'NewPassword456!',
            'password_confirmation' => 'NewPassword456!',
        ])->assertUnprocessable()->assertJsonValidationErrors('current_password');

        $this->withToken($token)->patchJson('/api/v1/users/me/password', [
            'current_password' => 'OldPassword123!',
            'password' => 'NewPassword456!',
            'password_confirmation' => 'different',
        ])->assertUnprocessable()->assertJsonValidationErrors('password');

        $this->withToken($token)->patchJson('/api/v1/users/me/password', [
            'current_password' => 'OldPassword123!',
            'password' => 'short',
            'password_confirmation' => 'short',
        ])->assertUnprocessable()->assertJsonValidationErrors('password');

        $this->assertTrue(Hash::check('OldPassword123!', $user->fresh()->password_hash));
    }

    public function test_tc_it_aut_026(): void
    {
        $user = User::factory()->create(['password_hash' => 'FinMate123!']);
        $this->withToken($user->createToken('test')->plainTextToken)
            ->patchJson('/api/v1/users/me/password', [
                'current_password' => 'FinMate123!',
                'password' => 'FinMate123!',
                'password_confirmation' => 'FinMate123!',
            ])->assertUnprocessable()->assertJsonValidationErrors('password');
        $this->assertTrue(Hash::check('FinMate123!', $user->fresh()->password_hash));
    }

    public function test_tc_it_aut_027(): void
    {
        $a = User::factory()->create(['password_hash' => 'FinMate123!']);
        $b = User::factory()->create();
        $a1 = $a->createToken('a1');
        $a2 = $a->createToken('a2');
        $b1 = $b->createToken('b1');
        $this->withToken($a1->plainTextToken)->patchJson('/api/v1/users/me/password', [
            'current_password' => 'FinMate123!',
            'password' => 'NewPassword456!',
            'password_confirmation' => 'NewPassword456!',
        ])->assertOk();
        foreach ([[$a1, $a], [$b1, $b]] as [$token, $user]) {
            $this->app['auth']->forgetGuards();
            $this->withToken($token->plainTextToken)->getJson('/api/v1/auth/me')
                ->assertOk()->assertJsonPath('data.user.user_id', $user->user_id);
        }
        $this->app['auth']->forgetGuards();
        $this->withToken($a2->plainTextToken)->getJson('/api/v1/auth/me')->assertUnauthorized();
        $this->assertDatabaseMissing('personal_access_tokens', ['id' => $a2->accessToken->getKey()]);
    }

    public function test_password_change_requires_authentication(): void
    {
        $this->patchJson('/api/v1/users/me/password', [
            'current_password' => 'OldPassword123!',
            'password' => 'NewPassword456!',
            'password_confirmation' => 'NewPassword456!',
        ])->assertUnauthorized();
    }

    public function test_profile_rejects_unsupported_http_methods(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->plainTextToken;

        foreach (['postJson', 'putJson', 'deleteJson'] as $method) {
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->{$method}('/api/v1/users/me')
                ->assertStatus(405)
                ->assertExactJson(['success' => false, 'message' => 'Method not allowed.']);
        }
    }

    public function test_tc_it_aut_051(): void
    {
        $user = User::factory()->create(['full_name' => 'Old Name']);
        $name = 'A';
        $this->withToken($user->createToken('test')->plainTextToken)
            ->patchJson('/api/v1/users/me', ['full_name' => $name])
            ->assertOk()->assertJsonPath('data.user.full_name', $name);
        $this->assertSame($name, $user->fresh()->full_name);
    }

    public function test_tc_it_aut_052(): void
    {
        $user = User::factory()->create(['full_name' => 'Old Name']);
        $name = str_repeat('A', 100);
        $this->withToken($user->createToken('test')->plainTextToken)
            ->patchJson('/api/v1/users/me', ['full_name' => $name])
            ->assertOk()->assertJsonPath('data.user.full_name', $name);
        $this->assertSame($name, $user->fresh()->full_name);
    }

    public function test_tc_it_aut_053(): void
    {
        $user = User::factory()->create(['full_name' => 'Old Name']);
        $name = str_repeat('A', 101);
        $this->withToken($user->createToken('test')->plainTextToken)
            ->patchJson('/api/v1/users/me', ['full_name' => $name])
            ->assertUnprocessable()->assertJsonValidationErrors('full_name');
        $this->assertSame('Old Name', $user->fresh()->full_name);
    }

    public function test_tc_it_aut_054(): void
    {
        $user = User::factory()->create(['full_name' => 'Old Name']);
        $name = '';
        $this->withToken($user->createToken('test')->plainTextToken)
            ->patchJson('/api/v1/users/me', ['full_name' => $name])
            ->assertUnprocessable()->assertJsonValidationErrors('full_name');
        $this->assertSame('Old Name', $user->fresh()->full_name);
    }

    public function test_tc_it_aut_055(): void
    {
        $user = User::factory()->create(['full_name' => 'Old Name']);
        $name = 123;
        $this->withToken($user->createToken('test')->plainTextToken)
            ->patchJson('/api/v1/users/me', ['full_name' => $name])
            ->assertUnprocessable()->assertJsonValidationErrors('full_name');
        $this->assertSame('Old Name', $user->fresh()->full_name);
    }

    public function test_tc_it_aut_044(): void
    {
        $user = User::factory()->create(['password_hash' => 'FinMate123!']);
        $token = $user->createToken('test');
        $payload = ['current_password' => 'FinMate123!', 'password' => 'NewPassword456!', 'password_confirmation' => 'NewPassword456!'];
        unset($payload['current_password']);
        $this->withToken($token->plainTextToken)->patchJson('/api/v1/users/me/password', $payload)
            ->assertUnprocessable()->assertJsonValidationErrors('current_password');
        $this->assertTrue(Hash::check('FinMate123!', $user->fresh()->password_hash));
        $this->assertDatabaseHas('personal_access_tokens', ['id' => $token->accessToken->getKey()]);
    }

    public function test_tc_it_aut_045(): void
    {
        $user = User::factory()->create(['password_hash' => 'FinMate123!']);
        $token = $user->createToken('test');
        $payload = ['current_password' => 'FinMate123!', 'password' => 'NewPassword456!', 'password_confirmation' => 'NewPassword456!'];
        $payload['current_password'] = 12345678;
        $this->withToken($token->plainTextToken)->patchJson('/api/v1/users/me/password', $payload)
            ->assertUnprocessable()->assertJsonValidationErrors('current_password');
        $this->assertTrue(Hash::check('FinMate123!', $user->fresh()->password_hash));
        $this->assertDatabaseHas('personal_access_tokens', ['id' => $token->accessToken->getKey()]);
    }

    public function test_tc_it_aut_046(): void
    {
        $user = User::factory()->create(['password_hash' => 'FinMate123!']);
        $token = $user->createToken('test');
        $payload = ['current_password' => 'FinMate123!', 'password' => 'NewPassword456!', 'password_confirmation' => 'NewPassword456!'];
        $payload['password'] = $payload['password_confirmation'] = 'Abcd123';
        $this->withToken($token->plainTextToken)->patchJson('/api/v1/users/me/password', $payload)
            ->assertUnprocessable()->assertJsonValidationErrors('password');
        $this->assertTrue(Hash::check('FinMate123!', $user->fresh()->password_hash));
        $this->assertDatabaseHas('personal_access_tokens', ['id' => $token->accessToken->getKey()]);
    }

    public function test_tc_it_aut_047(): void
    {
        $user = User::factory()->create(['password_hash' => 'FinMate123!']);
        $token = $user->createToken('test');
        $payload = ['current_password' => 'FinMate123!', 'password' => 'NewPassword456!', 'password_confirmation' => 'NewPassword456!'];
        unset($payload['password']);
        $this->withToken($token->plainTextToken)->patchJson('/api/v1/users/me/password', $payload)
            ->assertUnprocessable()->assertJsonValidationErrors('password');
        $this->assertTrue(Hash::check('FinMate123!', $user->fresh()->password_hash));
        $this->assertDatabaseHas('personal_access_tokens', ['id' => $token->accessToken->getKey()]);
    }

    public function test_tc_it_aut_056(): void
    {
        $user = User::factory()->create(['password_hash' => 'FinMate123!']);
        $token = $user->createToken('test');
        $payload = ['current_password' => 'FinMate123!', 'password' => 'NewPassword456!', 'password_confirmation' => 'NewPassword456!'];
        unset($payload['password_confirmation']);
        $this->withToken($token->plainTextToken)->patchJson('/api/v1/users/me/password', $payload)
            ->assertUnprocessable()->assertJsonValidationErrors('password');
        $this->assertTrue(Hash::check('FinMate123!', $user->fresh()->password_hash));
        $this->assertDatabaseHas('personal_access_tokens', ['id' => $token->accessToken->getKey()]);
    }

    public function test_tc_it_aut_057(): void
    {
        $user = User::factory()->create(['password_hash' => 'FinMate123!']);
        $token = $user->createToken('test');
        $payload = ['current_password' => 'FinMate123!', 'password' => 'NewPassword456!', 'password_confirmation' => 'NewPassword456!'];
        $payload['password_confirmation'] = 'Other123';
        $this->withToken($token->plainTextToken)->patchJson('/api/v1/users/me/password', $payload)
            ->assertUnprocessable()->assertJsonValidationErrors('password');
        $this->assertTrue(Hash::check('FinMate123!', $user->fresh()->password_hash));
        $this->assertDatabaseHas('personal_access_tokens', ['id' => $token->accessToken->getKey()]);
    }

    public function test_tc_it_aut_068(): void
    {
        $user = User::factory()->create(['password_hash' => 'FinMate123!']);
        $token = $user->createToken('test');
        $payload = ['current_password' => 'FinMate123!', 'password' => 'NewPassword456!', 'password_confirmation' => 'NewPassword456!'];
        $payload['current_password'] = '';
        $this->withToken($token->plainTextToken)->patchJson('/api/v1/users/me/password', $payload)
            ->assertUnprocessable()->assertJsonValidationErrors('current_password');
        $this->assertTrue(Hash::check('FinMate123!', $user->fresh()->password_hash));
        $this->assertDatabaseHas('personal_access_tokens', ['id' => $token->accessToken->getKey()]);
    }

    public function test_tc_it_aut_069(): void
    {
        $user = User::factory()->create(['password_hash' => 'FinMate123!']);
        $token = $user->createToken('test');
        $payload = ['current_password' => 'FinMate123!', 'password' => 'NewPassword456!', 'password_confirmation' => 'NewPassword456!'];
        $payload['password'] = '';
        $this->withToken($token->plainTextToken)->patchJson('/api/v1/users/me/password', $payload)
            ->assertUnprocessable()->assertJsonValidationErrors('password');
        $this->assertTrue(Hash::check('FinMate123!', $user->fresh()->password_hash));
        $this->assertDatabaseHas('personal_access_tokens', ['id' => $token->accessToken->getKey()]);
    }

    public function test_tc_it_aut_070(): void
    {
        $user = User::factory()->create(['password_hash' => 'FinMate123!']);
        $token = $user->createToken('test');
        $payload = ['current_password' => 'FinMate123!', 'password' => 'NewPassword456!', 'password_confirmation' => 'NewPassword456!'];
        $payload['password'] = $payload['password_confirmation'] = 12345678;
        $this->withToken($token->plainTextToken)->patchJson('/api/v1/users/me/password', $payload)
            ->assertUnprocessable()->assertJsonValidationErrors('password');
        $this->assertTrue(Hash::check('FinMate123!', $user->fresh()->password_hash));
        $this->assertDatabaseHas('personal_access_tokens', ['id' => $token->accessToken->getKey()]);
    }

    public function test_tc_it_aut_025(): void
    {
        $user = User::factory()->create(['password_hash' => 'FinMate123!']);
        $token = $user->createToken('test');
        $this->withToken($token->plainTextToken)->patchJson('/api/v1/users/me/password', [
            'current_password' => 'Wrong123',
            'password' => 'NewPassword456!',
            'password_confirmation' => 'NewPassword456!',
        ])->assertUnprocessable()->assertJsonValidationErrors('current_password');
        $this->assertTrue(Hash::check('FinMate123!', $user->fresh()->password_hash));
        $this->assertDatabaseHas('personal_access_tokens', ['id' => $token->accessToken->getKey()]);
    }
}
