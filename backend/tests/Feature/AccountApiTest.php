<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class AccountApiTest extends TestCase
{
    use DatabaseTransactions;

    public function test_user_can_create_list_filter_sort_and_view_an_account(): void
    {
        [$user, $token] = $this->userWithToken();
        $cash = $this->account($user, ['account_name' => 'Tiền mặt', 'account_type' => 'CASH']);

        $created = $this->withToken($token)->postJson('/api/v1/accounts', [
            'account_name' => ' BIDV ',
            'account_type' => 'REGULAR',
            'bank_name' => ' BIDV ',
            'bank_account_number' => ' 123456789 ',
            'initial_balance' => '500000.00',
        ])->assertCreated()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.account.account_name', 'BIDV')
            ->assertJsonPath('data.account.current_balance', '500000.00')
            ->assertJsonPath('data.account.status', 'ACTIVE')
            ->assertJsonMissingPath('data.account.user_id');

        $accountId = $created->json('data.account.account_id');
        $this->assertDatabaseHas('accounts', [
            'account_id' => $accountId,
            'user_id' => $user->user_id,
            'account_type' => 'REGULAR',
            'bank_account_number' => '123456789',
        ]);

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/accounts?type=REGULAR&status=ACTIVE&sort=account_name&direction=asc&per_page=1')
            ->assertOk()
            ->assertJsonCount(1, 'data.accounts')
            ->assertJsonPath('data.accounts.0.account_id', $accountId)
            ->assertJsonPath('data.pagination.total', 1)
            ->assertJsonPath('data.pagination.per_page', 1);

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/accounts/{$accountId}")
            ->assertOk()
            ->assertJsonPath('data.account.account_id', $accountId);

        $this->assertNotSame($cash->account_id, $accountId);
    }

    public function test_create_validation_cash_uniqueness_and_duplicate_bank_identity(): void
    {
        [$user, $token] = $this->userWithToken();
        $this->account($user, ['account_type' => 'CASH', 'account_name' => 'Tiền mặt']);

        $this->withToken($token)->postJson('/api/v1/accounts', [
            'account_name' => 'Another cash',
            'account_type' => 'CASH',
        ])->assertConflict()->assertJsonPath('success', false);

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson('/api/v1/accounts', [
            'account_name' => 'Missing bank fields',
            'account_type' => 'REGULAR',
            'initial_balance' => '-1',
            'user_id' => 999,
        ])->assertUnprocessable()
            ->assertJsonValidationErrors(['bank_name', 'bank_account_number', 'initial_balance', 'user_id']);

        $this->account($user, [
            'account_name' => 'Existing',
            'account_type' => 'REGULAR',
            'bank_name' => 'BIDV',
            'bank_account_number' => '123',
        ]);

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson('/api/v1/accounts', [
            'account_name' => 'Duplicate',
            'account_type' => 'SAVINGS',
            'bank_name' => 'bidv',
            'bank_account_number' => '123',
        ])->assertConflict();
    }

    public function test_user_can_update_bank_account_status_and_initial_balance_before_transactions(): void
    {
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, [
            'account_type' => 'SAVINGS',
            'bank_name' => 'Old Bank',
            'bank_account_number' => '111',
            'initial_balance' => '10.00',
        ]);

        $this->withToken($token)->patchJson("/api/v1/accounts/{$account->account_id}", [
            'account_name' => ' Savings ',
            'bank_name' => 'New Bank',
            'bank_account_number' => '222',
            'initial_balance' => '25.50',
            'status' => 'INACTIVE',
        ])->assertOk()
            ->assertJsonPath('data.account.account_name', 'Savings')
            ->assertJsonPath('data.account.current_balance', '25.50')
            ->assertJsonPath('data.account.status', 'INACTIVE');

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/accounts/{$account->account_id}", ['status' => 'ACTIVE'])
            ->assertOk()
            ->assertJsonPath('data.account.status', 'ACTIVE');
    }

    public function test_cash_cannot_be_inactivated_or_change_type(): void
    {
        [$user, $token] = $this->userWithToken();
        $cash = $this->account($user, ['account_type' => 'CASH', 'account_name' => 'Cash']);

        $this->withToken($token)->patchJson("/api/v1/accounts/{$cash->account_id}", ['status' => 'INACTIVE'])
            ->assertConflict();

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/accounts/{$cash->account_id}", ['account_type' => 'REGULAR'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['account_type']);

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/accounts/{$cash->account_id}", ['bank_name' => 'Not a bank'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['bank_name']);
    }

    public function test_initial_balance_is_locked_by_any_source_or_destination_transaction_including_cancelled(): void
    {
        [$user, $token] = $this->userWithToken();
        $source = $this->account($user, ['account_type' => 'CASH', 'account_name' => 'Cash']);
        $destination = $this->account($user, [
            'account_type' => 'REGULAR',
            'bank_name' => 'Bank',
            'bank_account_number' => '999',
        ]);
        $this->transaction($source, [
            'transaction_type' => 'TRANSFER',
            'destination_account_id' => $destination->account_id,
            'status' => 'CANCELLED',
        ]);

        foreach ([$source, $destination] as $account) {
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->patchJson("/api/v1/accounts/{$account->account_id}", ['initial_balance' => '100.00'])
                ->assertConflict()
                ->assertJsonPath('success', false);
        }
    }

    public function test_current_balances_and_summary_include_only_completed_due_transactions(): void
    {
        [$user, $token] = $this->userWithToken();
        $cash = $this->account($user, ['account_type' => 'CASH', 'account_name' => 'Cash', 'initial_balance' => '500.00']);
        $regular = $this->account($user, [
            'account_type' => 'REGULAR', 'bank_name' => 'A', 'bank_account_number' => '1', 'initial_balance' => '1000.00',
        ]);
        $savings = $this->account($user, [
            'account_type' => 'SAVINGS', 'bank_name' => 'B', 'bank_account_number' => '2', 'initial_balance' => '2000.00', 'status' => 'INACTIVE',
        ]);

        $this->transaction($cash, ['transaction_type' => 'INCOME', 'amount' => '100.00']);
        $this->transaction($cash, ['transaction_type' => 'EXPENSE', 'amount' => '50.00']);
        $this->transaction($cash, ['transaction_type' => 'EXPENSE', 'amount' => '999.00', 'status' => 'CANCELLED']);
        $this->transaction($cash, ['transaction_type' => 'INCOME', 'amount' => '999.00', 'transaction_date' => now()->addDay()]);
        $this->transaction($cash, ['transaction_type' => 'TRANSFER', 'amount' => '200.00', 'destination_account_id' => $regular->account_id]);
        $this->transaction($regular, ['transaction_type' => 'TRANSFER', 'amount' => '300.00', 'destination_account_id' => $savings->account_id]);

        $this->withToken($token)->getJson('/api/v1/accounts?sort=account_name')
            ->assertOk()
            ->assertJsonFragment(['account_id' => $cash->account_id, 'current_balance' => '350.00'])
            ->assertJsonFragment(['account_id' => $regular->account_id, 'current_balance' => '900.00'])
            ->assertJsonFragment(['account_id' => $savings->account_id, 'current_balance' => '2300.00']);

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/accounts/summary')
            ->assertOk()
            ->assertJsonPath('data.total_balance', '1250.00')
            ->assertJsonPath('data.active_total_balance', '1250.00')
            ->assertJsonPath('data.all_total_balance', '3550.00')
            ->assertJsonPath('data.cash_balance', '350.00')
            ->assertJsonPath('data.bank_balance', '900.00')
            ->assertJsonPath('data.accounts_count', 2)
            ->assertJsonPath('data.all_accounts_count', 3);
    }

    public function test_accounts_are_scoped_to_authenticated_user(): void
    {
        [$owner] = $this->userWithToken();
        [$attacker, $attackerToken] = $this->userWithToken();
        $owned = $this->account($owner, ['account_type' => 'CASH']);
        $this->account($attacker, ['account_type' => 'CASH']);

        $this->withToken($attackerToken)->getJson("/api/v1/accounts/{$owned->account_id}")->assertNotFound();
        $this->app['auth']->forgetGuards();
        $this->withToken($attackerToken)->patchJson("/api/v1/accounts/{$owned->account_id}", ['account_name' => 'Hacked'])->assertNotFound();
        $this->assertNotSame('Hacked', $owned->fresh()->account_name);

        $this->app['auth']->forgetGuards();
        $this->withToken($attackerToken)->getJson('/api/v1/accounts')
            ->assertOk()
            ->assertJsonMissing(['account_id' => $owned->account_id]);
    }

    public function test_account_routes_require_authentication_and_reject_unsupported_methods(): void
    {
        $this->getJson('/api/v1/accounts')->assertUnauthorized();
        $this->postJson('/api/v1/accounts', [])->assertUnauthorized();

        [$user, $token] = $this->userWithToken();
        $account = $this->account($user);
        foreach (['putJson', 'deleteJson'] as $method) {
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->{$method}("/api/v1/accounts/{$account->account_id}")
                ->assertStatus(405)
                ->assertExactJson(['success' => false, 'message' => 'Method not allowed.']);
        }
    }

    /** @return array{User, string} */
    private function userWithToken(): array
    {
        $user = User::factory()->create();

        return [$user, $user->createToken('test')->plainTextToken];
    }

    private function account(User $user, array $attributes = []): Account
    {
        return Account::query()->create(array_merge([
            'user_id' => $user->user_id,
            'account_name' => 'Account',
            'account_type' => 'REGULAR',
            'bank_name' => 'Bank',
            'bank_account_number' => fake()->unique()->numerify('########'),
            'initial_balance' => '0.00',
            'status' => 'ACTIVE',
        ], $attributes));
    }

    private function transaction(Account $source, array $attributes = []): void
    {
        DB::table('transactions')->insert(array_merge([
            'account_id' => $source->account_id,
            'category_id' => null,
            'schedule_id' => null,
            'transaction_type' => 'INCOME',
            'amount' => '10.00',
            'transaction_date' => now()->subMinute(),
            'destination_account_id' => null,
            'status' => 'COMPLETED',
        ], $attributes));
    }
}
