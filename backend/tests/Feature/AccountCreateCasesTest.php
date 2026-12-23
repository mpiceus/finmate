<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

class AccountCreateCasesTest extends TestCase
{
    use DatabaseTransactions;

    private function checkCreate(string $field, mixed $value, int $status, bool $omit = false): void
    {
        $user = User::factory()->create();
        $payload = [
            'account_name' => 'BIDV cá nhân',
            'account_type' => 'REGULAR',
            'bank_name' => 'BIDV',
            'bank_account_number' => '00123456789',
            'initial_balance' => '1000.00',
        ];
        if ($omit) {
            unset($payload[$field]);
        } else {
            $payload[$field] = $value;
        }
        $before = Account::query()->where('user_id', $user->user_id)->get()->toArray();
        $response = $this->withToken($user->createToken('test')->plainTextToken)
            ->postJson('/api/v1/accounts', $payload)->assertStatus($status);
        if ($status === 422) {
            $response->assertJsonValidationErrors([$field]);
            $this->assertSame($before, Account::query()->where('user_id', $user->user_id)->get()->toArray());

            return;
        }
        $balance = $payload['initial_balance'] ?? '0.00';
        $response->assertJsonPath('success', true)
            ->assertJsonPath('data.account.account_name', $payload['account_name'])
            ->assertJsonPath('data.account.account_type', $payload['account_type'])
            ->assertJsonPath('data.account.bank_name', $payload['bank_name'])
            ->assertJsonPath('data.account.bank_account_number', $payload['bank_account_number'])
            ->assertJsonPath('data.account.current_balance', $balance)
            ->assertJsonPath('data.account.status', 'ACTIVE');
        $this->assertDatabaseHas('accounts', array_merge($payload, [
            'account_id' => $response->json('data.account.account_id'),
            'user_id' => $user->user_id,
            'initial_balance' => $balance,
            'status' => 'ACTIVE',
        ]));
        $this->assertCount(count($before) + 1, Account::query()->where('user_id', $user->user_id)->get());
    }

    public function test_tc_it_acc_003(): void
    {
        $this->checkCreate('account_type', 'REGULAR', 201);
    }

    public function test_tc_it_acc_004(): void
    {
        $this->checkCreate('account_type', 'SAVINGS', 201);
    }

    public function test_tc_it_acc_005(): void
    {
        $this->checkCreate('account_type', 'CREDIT', 422);
    }

    public function test_tc_it_acc_006(): void
    {
        $this->checkCreate('account_type', null, 422, true);
    }

    public function test_tc_it_acc_007(): void
    {
        $this->checkCreate('account_name', 'A', 201);
    }

    public function test_tc_it_acc_008(): void
    {
        $this->checkCreate('account_name', str_repeat('A', 100), 201);
    }

    public function test_tc_it_acc_009(): void
    {
        $this->checkCreate('account_name', null, 422, true);
    }

    public function test_tc_it_acc_010(): void
    {
        $this->checkCreate('account_name', '', 422);
    }

    public function test_tc_it_acc_011(): void
    {
        $this->checkCreate('account_name', str_repeat('A', 101), 422);
    }

    public function test_tc_it_acc_012(): void
    {
        $this->checkCreate('account_name', 123, 422);
    }

    public function test_tc_it_acc_013(): void
    {
        $this->checkCreate('bank_name', 'A', 201);
    }

    public function test_tc_it_acc_014(): void
    {
        $this->checkCreate('bank_name', str_repeat('A', 100), 201);
    }

    public function test_tc_it_acc_015(): void
    {
        $this->checkCreate('bank_name', null, 422, true);
    }

    public function test_tc_it_acc_016(): void
    {
        $this->checkCreate('bank_name', '', 422);
    }

    public function test_tc_it_acc_017(): void
    {
        $this->checkCreate('bank_name', str_repeat('A', 101), 422);
    }

    public function test_tc_it_acc_018(): void
    {
        $this->checkCreate('bank_name', 123, 422);
    }

    public function test_tc_it_acc_019(): void
    {
        $this->checkCreate('bank_account_number', '1', 201);
    }

    public function test_tc_it_acc_020(): void
    {
        $this->checkCreate('bank_account_number', str_repeat('1', 50), 201);
    }

    public function test_tc_it_acc_021(): void
    {
        $this->checkCreate('bank_account_number', null, 422, true);
    }

    public function test_tc_it_acc_022(): void
    {
        $this->checkCreate('bank_account_number', '', 422);
    }

    public function test_tc_it_acc_023(): void
    {
        $this->checkCreate('bank_account_number', str_repeat('1', 51), 422);
    }

    public function test_tc_it_acc_024(): void
    {
        $this->checkCreate('bank_account_number', 123, 422);
    }

    public function test_tc_it_acc_025(): void
    {
        $this->checkCreate('bank_account_number', '001234', 201);
    }

    public function test_tc_it_acc_035(): void
    {
        $this->checkCreate('initial_balance', '0.00', 201);
    }

    public function test_tc_it_acc_036(): void
    {
        $this->checkCreate('initial_balance', '0.01', 201);
    }

    public function test_tc_it_acc_037(): void
    {
        $this->checkCreate('initial_balance', '9999999999999.99', 201);
    }

    public function test_tc_it_acc_038(): void
    {
        $this->checkCreate('initial_balance', '-0.01', 422);
    }

    public function test_tc_it_acc_039(): void
    {
        $this->checkCreate('initial_balance', '10000000000000', 422);
    }

    public function test_tc_it_acc_040(): void
    {
        $this->checkCreate('initial_balance', '0.001', 422);
    }

    public function test_tc_it_acc_041(): void
    {
        $this->checkCreate('initial_balance', 'abc', 422);
    }

    public function test_tc_it_acc_042(): void
    {
        $this->checkCreate('initial_balance', null, 201, true);
    }

    public function test_tc_it_acc_043(): void
    {
        $this->checkCreate('current_balance', 999999, 422);
    }

    public function test_tc_it_acc_045(): void
    {
        $this->checkCreate('status', 'INACTIVE', 422);
    }
}
