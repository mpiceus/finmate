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
}
