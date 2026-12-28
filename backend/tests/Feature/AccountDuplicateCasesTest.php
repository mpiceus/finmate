<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

class AccountDuplicateCasesTest extends TestCase
{
    use DatabaseTransactions;

    private function checkDuplicate(array $changes, int $status, array $existingChanges = [], bool $otherUser = false): void
    {
        $owner = User::factory()->create();
        $user = $otherUser ? User::factory()->create() : $owner;
        $payload = [
            'account_name' => 'BIDV cá nhân',
            'account_type' => 'REGULAR',
            'bank_name' => 'BIDV',
            'bank_account_number' => '00123456789',
            'initial_balance' => '1000.00',
        ];
        $existing = Account::query()->create(array_merge($payload, [
            'user_id' => $owner->user_id,
            'status' => 'ACTIVE',
        ], $existingChanges));
        $before = Account::query()->orderBy('account_id')->get()->toArray();
        $payload = array_replace($payload, $changes);
        $response = $this->withToken($user->createToken('test')->plainTextToken)
            ->postJson('/api/v1/accounts', $payload)->assertStatus($status);
        if ($status === 409) {
            $this->assertSame($before, Account::query()->orderBy('account_id')->get()->toArray());

            return;
        }
        $response->assertJsonPath('success', true)
            ->assertJsonPath('data.account.status', 'ACTIVE')
            ->assertJsonPath('data.account.current_balance', '1000.00')
            ->assertJsonPath('data.account.bank_name', $payload['bank_name'])
            ->assertJsonPath('data.account.bank_account_number', $payload['bank_account_number']);
        $this->assertDatabaseHas('accounts', array_merge($payload, [
            'account_id' => $response->json('data.account.account_id'),
            'user_id' => $user->user_id,
            'status' => 'ACTIVE',
        ]));
        $this->assertNotEquals($existing->account_id, $response->json('data.account.account_id'));
        $this->assertCount(count($before) + 1, Account::query()->get());
    }

    private function checkForbidden(string $field): void
    {
        $user = User::factory()->create();
        $other = User::factory()->create();
        $payload = [
            'account_name' => 'BIDV cá nhân',
            'account_type' => 'REGULAR',
            'bank_name' => 'BIDV',
            'bank_account_number' => '00123456789',
            'initial_balance' => '1000.00',
        ];
        $existing = Account::query()->create(array_merge($payload, [
            'user_id' => $other->user_id,
            'status' => 'ACTIVE',
        ]));
        $payload[$field] = $field === 'user_id' ? $other->user_id : $existing->account_id;
        $before = Account::query()->orderBy('account_id')->get()->toArray();
        $this->withToken($user->createToken('test')->plainTextToken)
            ->postJson('/api/v1/accounts', $payload)
            ->assertUnprocessable()->assertJsonValidationErrors([$field]);
        $this->assertSame($before, Account::query()->orderBy('account_id')->get()->toArray());
    }

    public function test_tc_it_acc_026(): void
    {
        $this->checkDuplicate([], 409);
    }

    public function test_tc_it_acc_027(): void
    {
        $this->checkDuplicate(['bank_name' => 'VCB'], 201);
    }

    public function test_tc_it_acc_028(): void
    {
        $this->checkDuplicate(['bank_account_number' => '00123456780'], 201);
    }

    public function test_tc_it_acc_029(): void
    {
        $this->checkDuplicate([], 201, [], true);
    }

    public function test_tc_it_acc_031(): void
    {
        $this->checkDuplicate(['bank_name' => 'bidv'], 409);
    }

    public function test_tc_it_acc_032(): void
    {
        $this->checkDuplicate(['bank_name' => ' BIDV '], 409);
    }

    public function test_tc_it_acc_033(): void
    {
        $this->checkDuplicate([], 409, ['status' => 'INACTIVE']);
    }

    public function test_tc_it_acc_034(): void
    {
        $this->checkDuplicate(['account_type' => 'SAVINGS'], 409);
    }

    public function test_tc_it_acc_044(): void
    {
        $this->checkForbidden('user_id');
    }

    public function test_tc_it_acc_046(): void
    {
        $this->checkForbidden('account_id');
    }
}
