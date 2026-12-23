<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

class AccountCashCasesTest extends TestCase
{
    use DatabaseTransactions;

    public function test_tc_it_acc_001(): void
    {
        $this->postJson('/api/v1/auth/register', ['full_name' => 'Cash Tester', 'email' => 'cash-login@example.com', 'password' => 'FinMate123!', 'password_confirmation' => 'FinMate123!'])->assertCreated();
        $user = User::query()->where('email', 'cash-login@example.com')->firstOrFail();
        $cash = Account::query()->where('user_id', $user->user_id)->where('account_type', 'CASH');
        $this->assertSame(1, $cash->count());
        $id = $cash->firstOrFail()->account_id;
        for ($i = 0; $i < 2; $i++) {
            $this->app['auth']->forgetGuards();
            $this->postJson('/api/v1/auth/login', ['email' => $user->email, 'password' => 'FinMate123!'])->assertOk();
            $this->assertSame(1, $cash->count());
            $account = $cash->firstOrFail();
            $this->assertSame('ACTIVE', $account->status);
            $this->assertSame($id, $account->account_id);
        }
    }

    public function test_tc_it_acc_002(): void
    {
        $user = User::factory()->create();
        Account::query()->create(['user_id' => $user->user_id, 'account_name' => 'Cash', 'account_type' => 'CASH', 'bank_name' => null, 'bank_account_number' => null, 'initial_balance' => '0.00', 'status' => 'ACTIVE']);
        $before = Account::query()->where('user_id', $user->user_id)->get()->toArray();
        $this->withToken($user->createToken('test')->plainTextToken)->postJson('/api/v1/accounts', ['account_name' => 'Another cash', 'account_type' => 'CASH'])->assertConflict();
        $this->assertSame($before, Account::query()->where('user_id', $user->user_id)->get()->toArray());
    }
}
