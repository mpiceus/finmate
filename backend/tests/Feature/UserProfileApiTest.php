<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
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
}
