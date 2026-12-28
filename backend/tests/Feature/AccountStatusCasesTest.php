<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\Category;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class AccountStatusCasesTest extends TestCase
{
    use DatabaseTransactions;

    private function fixture(string $status = 'INACTIVE'): array
    {
        $user = User::factory()->create();
        $base = ['user_id' => $user->user_id, 'account_name' => 'Account', 'account_type' => 'REGULAR', 'bank_name' => 'BIDV', 'initial_balance' => '1000.00'];
        $a = Account::query()->create($base + ['bank_account_number' => '001', 'status' => $status]);
        $b = Account::query()->create($base + ['bank_account_number' => '002', 'status' => 'ACTIVE']);
        return [$user, $user->createToken('test')->plainTextToken, $a, $b];
    }

    private function balance(string $token, Account $account, string $expected): void
    {
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/accounts/'.$account->account_id)
            ->assertOk()->assertJsonPath('data.account.current_balance', $expected);
    }

    private function transaction(User $user, Account $source, string $type, ?Account $destination = null): array
    {
        $category = $type === 'TRANSFER' ? null : Category::query()->create([
            'user_id' => $user->user_id, 'category_name' => 'Test '.$type, 'category_type' => $type, 'status' => 'ACTIVE',
        ]);
        return ['account_id' => $source->account_id, 'transaction_type' => $type, 'amount' => '200.00',
            'category_id' => $category?->category_id, 'destination_account_id' => $destination?->account_id,
            'transaction_date' => now()->subMinute()->toDateTimeString()];
    }

    private function rejected(string $type, bool $incoming = false): void
    {
        [$user, $token, $a, $b] = $this->fixture();
        $payload = $this->transaction($user, $incoming ? $b : $a, $type, $type === 'TRANSFER' ? ($incoming ? $a : $b) : null);
        $before = DB::table('transactions')->orderBy('transaction_id')->get()->toArray();
        $response = $this->withToken($token)->postJson('/api/v1/transactions', $payload);
        $this->assertContains($response->status(), [409, 422]);
        $this->assertEquals($before, DB::table('transactions')->orderBy('transaction_id')->get()->toArray());
        $this->balance($token, $a, '1000.00');
        $this->balance($token, $b, '1000.00');
        // Positive control: identical payload, only account status changes.
        $a->update(['status' => 'ACTIVE']);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson('/api/v1/transactions', $payload)->assertCreated();
    }

    public function test_tc_it_acc_098(): void
    {
        [$user, $token, $a] = $this->fixture('ACTIVE');
        foreach (['INCOME' => '200.00', 'EXPENSE' => '100.00'] as $type => $amount) {
            $payload = $this->transaction($user, $a, $type);
            $payload['amount'] = $amount;
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->postJson('/api/v1/transactions', $payload)->assertCreated();
        }
        $before = DB::table('transactions')->orderBy('transaction_id')->get()->toArray();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson('/api/v1/accounts/'.$a->account_id, ['status' => 'INACTIVE'])
            ->assertOk()->assertJsonPath('data.account.status', 'INACTIVE')->assertJsonPath('data.account.current_balance', '1100.00');
        $this->assertSame('INACTIVE', $a->fresh()->status);
        $this->balance($token, $a, '1100.00');
        $this->assertEquals($before, DB::table('transactions')->orderBy('transaction_id')->get()->toArray());
    }

    public function test_tc_it_acc_100(): void
    {
        $this->rejected('INCOME');
    }

    public function test_tc_it_acc_101(): void
    {
        $this->rejected('EXPENSE');
    }

    public function test_tc_it_acc_102(): void
    {
        $this->rejected('TRANSFER');
    }

    public function test_tc_it_acc_103(): void
    {
        $this->rejected('TRANSFER', true);
    }

    public function test_tc_it_acc_106(): void
    {
        [, $token, $a] = $this->fixture();
        $this->withToken($token)->patchJson('/api/v1/accounts/'.$a->account_id, ['status' => 'ACTIVE'])
            ->assertOk()->assertJsonPath('data.account.status', 'ACTIVE');
        $this->assertSame('ACTIVE', $a->fresh()->status);
        $this->balance($token, $a, '1000.00');
    }

    public function test_tc_it_acc_107(): void
    {
        [$user, $token, $a] = $this->fixture();
        $this->withToken($token)->patchJson('/api/v1/accounts/'.$a->account_id, ['status' => 'ACTIVE'])->assertOk();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson('/api/v1/transactions', $this->transaction($user, $a, 'INCOME'))->assertCreated();
        $this->balance($token, $a, '1200.00');
        $this->assertDatabaseHas('transactions', ['account_id' => $a->account_id, 'amount' => '200.00', 'status' => 'COMPLETED']);
    }
}
