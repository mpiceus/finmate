<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class AuthCoreCasesTest extends TestCase
{
    use DatabaseTransactions;

    private function registration(): array
    {
        return [
            'full_name' => 'Nguyen Van A',
            'email' => 'new@example.com',
            'password' => 'FinMate123!',
            'password_confirmation' => 'FinMate123!',
        ];
    }

    private function counts(): array
    {
        return array_map(fn ($table) => DB::table($table)->count(), ['users', 'accounts', 'categories', 'personal_access_tokens']);
    }

    public function test_tc_it_aut_002(): void
    {
        User::factory()->create(['email' => 'used@example.com']);
        $payload = $this->registration();
        $payload['email'] = 'used@example.com';
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('email');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_003(): void
    {
        User::factory()->create(['email' => 'used@example.com']);
        $payload = $this->registration();
        $payload['email'] = ' used@example.com ';
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('email');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_005(): void
    {
        $payload = $this->registration();
        $payload['full_name'] = 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('full_name');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_006(): void
    {
        $payload = $this->registration();
        $payload['full_name'] = 123;
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('full_name');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_007(): void
    {
        $payload = $this->registration();
        $payload['password'] = 'Abcd123';
        $payload['password_confirmation'] = 'Abcd123';
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('password');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_009(): void
    {
        $payload = $this->registration();
        $payload['password_confirmation'] = 'Other123';
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('password');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_033(): void
    {
        $payload = $this->registration();
        unset($payload['full_name']);
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('full_name');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_034(): void
    {
        $payload = $this->registration();
        $payload['full_name'] = '';
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('full_name');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_035(): void
    {
        $payload = $this->registration();
        unset($payload['email']);
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('email');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_036(): void
    {
        $payload = $this->registration();
        $payload['email'] = '';
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('email');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_037(): void
    {
        $payload = $this->registration();
        $payload['email'] = 'invalid-email';
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('email');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_040(): void
    {
        $payload = $this->registration();
        unset($payload['password']);
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('password');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_041(): void
    {
        $payload = $this->registration();
        $payload['password'] = 12345678;
        $payload['password_confirmation'] = 12345678;
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('password');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_042(): void
    {
        $payload = $this->registration();
        unset($payload['password_confirmation']);
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('password');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_060(): void
    {
        User::factory()->create(['email' => 'used@example.com']);
        $payload = $this->registration();
        $payload['email'] = 'USED@EXAMPLE.COM';
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('email');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_062(): void
    {
        $payload = $this->registration();
        $payload['password'] = '';
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('password');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_008(): void
    {
        $payload = $this->registration();
        $payload['password'] = $payload['password_confirmation'] = 'Abcd1234';
        $this->postJson('/api/v1/auth/register', $payload)->assertCreated();
        $this->assertDatabaseHas('users', ['email' => $payload['email'], 'full_name' => $payload['full_name']]);
    }

    public function test_tc_it_aut_031(): void
    {
        $payload = $this->registration();
        $payload['full_name'] = 'A';
        $this->postJson('/api/v1/auth/register', $payload)->assertCreated();
        $this->assertDatabaseHas('users', ['email' => $payload['email'], 'full_name' => $payload['full_name']]);
    }

    public function test_tc_it_aut_032(): void
    {
        $payload = $this->registration();
        $payload['full_name'] = str_repeat('A', 100);
        $this->postJson('/api/v1/auth/register', $payload)->assertCreated();
        $this->assertDatabaseHas('users', ['email' => $payload['email'], 'full_name' => $payload['full_name']]);
    }

    public function test_tc_it_aut_039(): void
    {
        $payload = $this->registration();
        $payload['password'] = $payload['password_confirmation'] = 'Abcd12345';
        $this->postJson('/api/v1/auth/register', $payload)->assertCreated();
        $this->assertDatabaseHas('users', ['email' => $payload['email'], 'full_name' => $payload['full_name']]);
    }

    public function test_tc_it_aut_061(): void
    {
        $payload = $this->registration();
        $payload['email'] = str_repeat('a', 64).'@'.str_repeat('b', 63).'.'.str_repeat('c', 63).'.'.str_repeat('d', 55).'.com';
        $this->assertSame(255, strlen($payload['email']));
        $this->postJson('/api/v1/auth/register', $payload)->assertCreated();
        $this->assertDatabaseHas('users', ['email' => $payload['email'], 'full_name' => $payload['full_name']]);
    }

    public function test_tc_it_aut_038(): void
    {
        $payload = $this->registration();
        $payload['email'] = str_repeat('a', 64).'@'.str_repeat('b', 63).'.'.str_repeat('c', 63).'.'.str_repeat('d', 56).'.com';
        $this->assertSame(256, strlen($payload['email']));
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('email');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_043(): void
    {
        User::factory()->create(['email' => 'login@example.com', 'password_hash' => 'FinMate123!']);
        $payload = ['email' => 'login@example.com', 'password' => 'FinMate123!'];
        unset($payload['password']);
        $before = $this->counts();
        $this->postJson('/api/v1/auth/login', $payload)->assertUnprocessable()->assertJsonValidationErrors('password');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_063(): void
    {
        User::factory()->create(['email' => 'login@example.com', 'password_hash' => 'FinMate123!']);
        $payload = ['email' => 'login@example.com', 'password' => 'FinMate123!'];
        unset($payload['email']);
        $before = $this->counts();
        $this->postJson('/api/v1/auth/login', $payload)->assertUnprocessable()->assertJsonValidationErrors('email');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_064(): void
    {
        User::factory()->create(['email' => 'login@example.com', 'password_hash' => 'FinMate123!']);
        $payload = ['email' => 'login@example.com', 'password' => 'FinMate123!'];
        $payload['email'] = '';
        $before = $this->counts();
        $this->postJson('/api/v1/auth/login', $payload)->assertUnprocessable()->assertJsonValidationErrors('email');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_065(): void
    {
        User::factory()->create(['email' => 'login@example.com', 'password_hash' => 'FinMate123!']);
        $payload = ['email' => 'login@example.com', 'password' => 'FinMate123!'];
        $payload['email'] = 'invalid-email';
        $before = $this->counts();
        $this->postJson('/api/v1/auth/login', $payload)->assertUnprocessable()->assertJsonValidationErrors('email');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_066(): void
    {
        User::factory()->create(['email' => 'login@example.com', 'password_hash' => 'FinMate123!']);
        $payload = ['email' => 'login@example.com', 'password' => 'FinMate123!'];
        $payload['email'] = str_repeat('a', 64).'@'.str_repeat('b', 63).'.'.str_repeat('c', 63).'.'.str_repeat('d', 56).'.com';
        $before = $this->counts();
        $this->postJson('/api/v1/auth/login', $payload)->assertUnprocessable()->assertJsonValidationErrors('email');
        $this->assertSame($before, $this->counts());
    }

    public function test_tc_it_aut_067(): void
    {
        User::factory()->create(['email' => 'login@example.com', 'password_hash' => 'FinMate123!']);
        $payload = ['email' => 'login@example.com', 'password' => 'FinMate123!'];
        $payload['password'] = '';
        $before = $this->counts();
        $this->postJson('/api/v1/auth/login', $payload)->assertUnprocessable()->assertJsonValidationErrors('password');
        $this->assertSame($before, $this->counts());
    }


    public function test_tc_it_aut_072(): void
    {
        $payload = $this->registration();
        $payload['email'] = str_repeat('a', 64).'@'.str_repeat('b', 63).'.'.str_repeat('c', 62).'.'.str_repeat('d', 57).'.com';
        $this->assertSame(253, strlen($payload['email']));
        $this->postJson('/api/v1/auth/register', $payload)->assertCreated();
        $this->assertDatabaseHas('users', ['email' => $payload['email']]);
    }


    public function test_tc_it_aut_073(): void
    {
        $payload = $this->registration();
        $payload['email'] = str_repeat('a', 64).'@'.str_repeat('b', 63).'.'.str_repeat('c', 62).'.'.str_repeat('d', 59).'.com';
        $this->assertSame(255, strlen($payload['email']));
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('email');
        $this->assertSame($before, $this->counts());
    }


    public function test_tc_it_aut_075(): void
    {
        $payload = $this->registration();
        $payload['email'] = str_repeat('a', 32).'@'.str_repeat('b', 62).'.'.str_repeat('c', 20).'.com';
        $this->assertSame(120, strlen($payload['email']));
        $this->postJson('/api/v1/auth/register', $payload)->assertCreated();
        $this->assertDatabaseHas('users', ['email' => $payload['email']]);
    }


    public function test_tc_it_aut_076(): void
    {
        $payload = $this->registration();
        $payload['email'] = str_repeat('a', 32).'@'.str_repeat('b', 63).'.'.str_repeat('c', 20).'.com';
        $this->assertSame(121, strlen($payload['email']));
        $this->postJson('/api/v1/auth/register', $payload)->assertCreated();
        $this->assertDatabaseHas('users', ['email' => $payload['email']]);
    }


    public function test_tc_it_aut_077(): void
    {
        $payload = $this->registration();
        $payload['email'] = str_repeat('a', 32).'@'.str_repeat('b', 64).'.'.str_repeat('c', 20).'.com';
        $this->assertSame(122, strlen($payload['email']));
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('email');
        $this->assertSame($before, $this->counts());
    }


    public function test_tc_it_aut_078(): void
    {
        $payload = $this->registration();
        $payload['email'] = str_repeat('a', 32).'@'.str_repeat('b', 20).'.'.str_repeat('c', 62).'.com';
        $this->assertSame(120, strlen($payload['email']));
        $this->postJson('/api/v1/auth/register', $payload)->assertCreated();
        $this->assertDatabaseHas('users', ['email' => $payload['email']]);
    }


    public function test_tc_it_aut_079(): void
    {
        $payload = $this->registration();
        $payload['email'] = str_repeat('a', 32).'@'.str_repeat('b', 20).'.'.str_repeat('c', 63).'.com';
        $this->assertSame(121, strlen($payload['email']));
        $this->postJson('/api/v1/auth/register', $payload)->assertCreated();
        $this->assertDatabaseHas('users', ['email' => $payload['email']]);
    }


    public function test_tc_it_aut_080(): void
    {
        $payload = $this->registration();
        $payload['email'] = str_repeat('a', 32).'@'.str_repeat('b', 20).'.'.str_repeat('c', 64).'.com';
        $this->assertSame(122, strlen($payload['email']));
        $before = $this->counts();
        $this->postJson('/api/v1/auth/register', $payload)->assertUnprocessable()->assertJsonValidationErrors('email');
        $this->assertSame($before, $this->counts());
    }


    public function test_tc_it_aut_081(): void
    {
        $payload = $this->registration();
        $payload['email'] = str_repeat('a', 63).'@'.str_repeat('b', 20).'.'.str_repeat('c', 20).'.com';
        $this->assertSame(109, strlen($payload['email']));
        $this->postJson('/api/v1/auth/register', $payload)->assertCreated();
        $this->assertDatabaseHas('users', ['email' => $payload['email']]);
    }


    public function test_tc_it_aut_082(): void
    {
        $payload = $this->registration();
        $payload['email'] = str_repeat('a', 64).'@'.str_repeat('b', 20).'.'.str_repeat('c', 20).'.com';
        $this->assertSame(110, strlen($payload['email']));
        $this->postJson('/api/v1/auth/register', $payload)->assertCreated();
        $this->assertDatabaseHas('users', ['email' => $payload['email']]);
    }


    public function test_tc_it_aut_083(): void
    {
        $payload = $this->registration();
        $payload['email'] = str_repeat('a', 65).'@'.str_repeat('b', 20).'.'.str_repeat('c', 20).'.com';
        $this->assertSame(111, strlen($payload['email']));
        $before = $this->counts();
        $response = $this->postJson('/api/v1/auth/register', $payload);
        fwrite(STDERR, 'LOCAL-API-65 status='.$response->status().' persisted='.(int) User::where('email', $payload['email'])->exists().PHP_EOL);
        $response->assertUnprocessable()->assertJsonValidationErrors('email');
        $this->assertSame($before, $this->counts());
    }
}
