<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\Category;
use App\Models\User;
use Illuminate\Database\Events\QueryExecuted;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\DB;
use PDO;
use Tests\TestCase;

class TransactionApiTest extends TestCase
{
    use DatabaseTransactions;

    public function test_phase_one_core_money_flow_end_to_end(): void
    {
        $registered = $this->postJson('/api/v1/auth/register', [
            'full_name' => 'Core Flow User',
            'email' => 'core-flow@example.com',
            'password' => 'StrongPass123!',
            'password_confirmation' => 'StrongPass123!',
        ])->assertCreated();
        $token = $registered->json('data.token');
        $userId = $registered->json('data.user.user_id');
        $cash = Account::query()->where('user_id', $userId)->where('account_type', 'CASH')->firstOrFail();

        $this->assertSame(1, Account::query()->where('user_id', $userId)->where('account_type', 'CASH')->count());
        $this->assertSame('0.00', $cash->initial_balance);
        $this->assertSame(57, Category::query()->where('user_id', $userId)->count());

        $this->app['auth']->forgetGuards();
        $bidvResponse = $this->withToken($token)->postJson('/api/v1/accounts', [
            'account_name' => 'BIDV',
            'account_type' => 'REGULAR',
            'bank_name' => 'BIDV',
            'bank_account_number' => '123456789',
            'initial_balance' => '1000000.00',
        ])->assertCreated()->assertJsonPath('data.account.current_balance', '1000000.00');
        $bidvId = $bidvResponse->json('data.account.account_id');
        $incomeCategory = Category::query()->where('user_id', $userId)->where('category_type', 'INCOME')->where('status', 'ACTIVE')->firstOrFail();
        $expenseCategory = Category::query()->where('user_id', $userId)->where('category_type', 'EXPENSE')->where('status', 'ACTIVE')->firstOrFail();

        $this->app['auth']->forgetGuards();
        $this->postTransaction($token, [
            'account_id' => $bidvId,
            'category_id' => $incomeCategory->category_id,
            'transaction_type' => 'INCOME',
            'amount' => '5000000.00',
        ])->assertCreated();
        $this->assertAccountBalance($token, $bidvId, '6000000.00');

        $this->app['auth']->forgetGuards();
        $this->postTransaction($token, [
            'account_id' => $bidvId,
            'destination_account_id' => $cash->account_id,
            'category_id' => null,
            'transaction_type' => 'TRANSFER',
            'amount' => '2000000.00',
        ])->assertCreated();
        $this->assertAccountBalance($token, $bidvId, '4000000.00');
        $this->assertAccountBalance($token, $cash->account_id, '2000000.00');

        $this->app['auth']->forgetGuards();
        $this->postTransaction($token, [
            'account_id' => $cash->account_id,
            'category_id' => $expenseCategory->category_id,
            'transaction_type' => 'EXPENSE',
            'amount' => '150000.00',
        ])->assertCreated();
        $this->assertAccountBalance($token, $cash->account_id, '1850000.00');

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/accounts/summary')
            ->assertOk()
            ->assertJsonPath('data.active_total_balance', '5850000.00')
            ->assertJsonPath('data.all_total_balance', '5850000.00');

        $this->app['auth']->forgetGuards();
        $this->postTransaction($token, [
            'account_id' => $cash->account_id,
            'category_id' => $expenseCategory->category_id,
            'transaction_type' => 'EXPENSE',
            'amount' => '2000000.00',
        ])->assertConflict();
        $this->assertAccountBalance($token, $cash->account_id, '1850000.00');
        $this->assertSame(3, DB::table('transactions')->whereIn('account_id', [$bidvId, $cash->account_id])->count());
    }

    public function test_crud_list_filter_and_detail_use_consistent_contract(): void
    {
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '500.00');
        $category = $this->category($user, 'EXPENSE');
        $created = $this->postTransaction($token, ['account_id' => $account->account_id, 'category_id' => $category->category_id, 'transaction_type' => 'EXPENSE', 'amount' => '100.00'])
            ->assertCreated()->assertJsonPath('data.transaction.status', 'COMPLETED');
        $id = $created->json('data.transaction.transaction_id');

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/transactions?type=EXPENSE&status=COMPLETED&per_page=1')
            ->assertOk()->assertJsonPath('data.transactions.0.transaction_id', $id)->assertJsonPath('data.pagination.total', 1);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/transactions/{$id}")->assertOk()->assertJsonPath('data.transaction.amount', '100.00');
    }

    public function test_insufficient_balance_and_backdated_transaction_return_409_without_writes(): void
    {
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '500.00');
        $category = $this->category($user, 'EXPENSE');
        $this->postTransaction($token, ['account_id' => $account->account_id, 'category_id' => $category->category_id, 'transaction_type' => 'EXPENSE', 'amount' => '400.00', 'transaction_date' => '2026-10-15 10:00:00'])->assertCreated();

        $this->app['auth']->forgetGuards();
        $this->postTransaction($token, ['account_id' => $account->account_id, 'category_id' => $category->category_id, 'transaction_type' => 'EXPENSE', 'amount' => '200.00', 'transaction_date' => '2026-10-12 10:00:00'])
            ->assertConflict()->assertJsonPath('success', false);
        $this->assertSame(1, DB::table('transactions')->where('account_id', $account->account_id)->count());
    }

    public function test_future_transactions_are_validated_but_do_not_affect_current_balance(): void
    {
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '100.00');
        $category = $this->category($user, 'EXPENSE');
        $this->postTransaction($token, ['account_id' => $account->account_id, 'category_id' => $category->category_id, 'transaction_type' => 'EXPENSE', 'amount' => '80.00', 'transaction_date' => now()->addDays(10)->toDateTimeString()])->assertCreated();
        $this->app['auth']->forgetGuards();
        $this->postTransaction($token, ['account_id' => $account->account_id, 'category_id' => $category->category_id, 'transaction_type' => 'EXPENSE', 'amount' => '30.00', 'transaction_date' => now()->addDays(5)->toDateTimeString()])->assertConflict();

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/accounts/{$account->account_id}")->assertJsonPath('data.account.current_balance', '100.00');
    }

    public function test_transfer_requires_owned_active_distinct_accounts_and_updates_both_balances(): void
    {
        [$user, $token] = $this->userWithToken();
        $source = $this->account($user, '300.00');
        $destination = $this->account($user, '50.00', 'SAVINGS');
        $this->postTransaction($token, ['account_id' => $source->account_id, 'destination_account_id' => $destination->account_id, 'category_id' => null, 'transaction_type' => 'TRANSFER', 'amount' => '200.00'])->assertCreated();

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/accounts/{$source->account_id}")->assertJsonPath('data.account.current_balance', '100.00');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/accounts/{$destination->account_id}")->assertJsonPath('data.account.current_balance', '250.00');

        $destination->update(['status' => 'INACTIVE']);
        $this->app['auth']->forgetGuards();
        $this->postTransaction($token, ['account_id' => $source->account_id, 'destination_account_id' => $destination->account_id, 'category_id' => null, 'transaction_type' => 'TRANSFER', 'amount' => '1.00'])->assertUnprocessable();
    }

    public function test_patch_rechecks_old_and_new_accounts_and_cancel_rechecks_following_transactions(): void
    {
        [$user, $token] = $this->userWithToken();
        $a = $this->account($user, '500.00');
        $b = $this->account($user, '100.00', 'SAVINGS');
        $expense = $this->category($user, 'EXPENSE');
        $income = $this->category($user, 'INCOME');
        $transaction = $this->postTransaction($token, ['account_id' => $a->account_id, 'category_id' => $expense->category_id, 'transaction_type' => 'EXPENSE', 'amount' => '200.00'])->json('data.transaction.transaction_id');

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/transactions/{$transaction}", ['account_id' => $b->account_id])
            ->assertConflict();
        $this->assertDatabaseHas('transactions', ['transaction_id' => $transaction, 'account_id' => $a->account_id]);

        $incomeId = $this->postTransaction($token, ['account_id' => $b->account_id, 'category_id' => $income->category_id, 'transaction_type' => 'INCOME', 'amount' => '200.00', 'transaction_date' => '2026-10-10'])->json('data.transaction.transaction_id');
        $this->postTransaction($token, ['account_id' => $b->account_id, 'category_id' => $expense->category_id, 'transaction_type' => 'EXPENSE', 'amount' => '250.00', 'transaction_date' => '2026-10-15'])->assertCreated();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->deleteJson("/api/v1/transactions/{$incomeId}")->assertConflict();
        $this->assertDatabaseHas('transactions', ['transaction_id' => $incomeId, 'status' => 'COMPLETED']);
    }

    public function test_category_rules_cancelled_immutability_ownership_and_protected_fields(): void
    {
        [$user, $token] = $this->userWithToken();
        [$other] = $this->userWithToken();
        $account = $this->account($user, '100.00');
        $foreign = $this->account($other, '100.00');
        $expense = $this->category($user, 'EXPENSE');
        $expense->update(['status' => 'INACTIVE']);

        $this->postTransaction($token, ['account_id' => $account->account_id, 'category_id' => $expense->category_id, 'transaction_type' => 'EXPENSE', 'amount' => '1.00'])->assertUnprocessable();
        $this->app['auth']->forgetGuards();
        $this->postTransaction($token, ['account_id' => $foreign->account_id, 'category_id' => $expense->category_id, 'transaction_type' => 'EXPENSE', 'amount' => '1.00'])->assertUnprocessable();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson('/api/v1/transactions', ['status' => 'CANCELLED', 'schedule_id' => 1])->assertUnprocessable()->assertJsonValidationErrors(['status', 'schedule_id']);
    }

    public function test_write_path_executes_advisory_and_row_locks(): void
    {
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '100.00');
        $category = $this->category($user, 'EXPENSE');
        $queries = [];
        DB::listen(function (QueryExecuted $query) use (&$queries): void {
            $queries[] = strtolower($query->sql);
        });

        $this->postTransaction($token, ['account_id' => $account->account_id, 'category_id' => $category->category_id, 'transaction_type' => 'EXPENSE', 'amount' => '10.00'])->assertCreated();
        $this->assertTrue(collect($queries)->contains(fn ($sql) => str_contains($sql, 'pg_advisory_xact_lock')));
        $this->assertTrue(collect($queries)->contains(fn ($sql) => str_contains($sql, 'for update')));
    }

    public function test_soft_cancel_is_204_cancelled_is_immutable_and_other_users_receive_404(): void
    {
        [$owner, $ownerToken] = $this->userWithToken();
        [, $otherToken] = $this->userWithToken();
        $account = $this->account($owner, '100.00');
        $category = $this->category($owner, 'EXPENSE');
        $id = $this->postTransaction($ownerToken, [
            'account_id' => $account->account_id,
            'category_id' => $category->category_id,
            'transaction_type' => 'EXPENSE',
            'amount' => '10.00',
        ])->json('data.transaction.transaction_id');

        $this->app['auth']->forgetGuards();
        $this->withToken($otherToken)->getJson("/api/v1/transactions/{$id}")->assertNotFound();
        $this->app['auth']->forgetGuards();
        $this->withToken($otherToken)->patchJson("/api/v1/transactions/{$id}", ['amount' => '1.00'])->assertNotFound();
        $this->app['auth']->forgetGuards();
        $this->withToken($otherToken)->deleteJson("/api/v1/transactions/{$id}")->assertNotFound();

        $this->app['auth']->forgetGuards();
        $this->withToken($ownerToken)->deleteJson("/api/v1/transactions/{$id}")->assertNoContent();
        $this->assertDatabaseHas('transactions', ['transaction_id' => $id, 'status' => 'CANCELLED']);
        $this->app['auth']->forgetGuards();
        $this->withToken($ownerToken)->patchJson("/api/v1/transactions/{$id}", ['amount' => '5.00'])->assertConflict();
        $this->app['auth']->forgetGuards();
        $this->withToken($ownerToken)->deleteJson("/api/v1/transactions/{$id}")->assertConflict();
    }

    public function test_transactions_with_the_same_timestamp_use_transaction_id_order(): void
    {
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '0.00');
        $income = $this->category($user, 'INCOME');
        $expense = $this->category($user, 'EXPENSE');
        $timestamp = '2026-10-22 10:00:00';

        $incomeId = $this->postTransaction($token, [
            'account_id' => $account->account_id,
            'category_id' => $income->category_id,
            'transaction_type' => 'INCOME',
            'amount' => '100.00',
            'transaction_date' => $timestamp,
        ])->assertCreated()->json('data.transaction.transaction_id');

        $this->app['auth']->forgetGuards();
        $expenseId = $this->postTransaction($token, [
            'account_id' => $account->account_id,
            'category_id' => $expense->category_id,
            'transaction_type' => 'EXPENSE',
            'amount' => '100.00',
            'transaction_date' => $timestamp,
        ])->assertCreated()->json('data.transaction.transaction_id');

        $this->assertGreaterThan($incomeId, $expenseId);
        $this->app['auth']->forgetGuards();
        $this->postTransaction($token, [
            'account_id' => $account->account_id,
            'category_id' => $expense->category_id,
            'transaction_type' => 'EXPENSE',
            'amount' => '1.00',
            'transaction_date' => $timestamp,
        ])->assertConflict();
        $this->assertSame(2, DB::table('transactions')->where('account_id', $account->account_id)->count());
    }

    public function test_postgresql_advisory_lock_serializes_two_real_database_sessions(): void
    {
        $connection = config('database.connections.pgsql');
        $dsn = sprintf(
            'pgsql:host=%s;port=%s;dbname=%s;sslmode=%s',
            $connection['host'],
            $connection['port'],
            $connection['database'],
            $connection['sslmode'],
        );
        $first = new PDO($dsn, $connection['username'], $connection['password']);
        $second = new PDO($dsn, $connection['username'], $connection['password']);
        $lockKey = 2_000_000_000;

        try {
            $first->beginTransaction();
            $second->beginTransaction();
            $first->query("SELECT pg_advisory_xact_lock({$lockKey})");

            $this->assertFalse((bool) $second->query("SELECT pg_try_advisory_xact_lock({$lockKey})")->fetchColumn());
            $first->rollBack();
            $this->assertTrue((bool) $second->query("SELECT pg_try_advisory_xact_lock({$lockKey})")->fetchColumn());
        } finally {
            if ($first->inTransaction()) {
                $first->rollBack();
            }
            if ($second->inTransaction()) {
                $second->rollBack();
            }
        }
    }

    private function postTransaction(string $token, array $data)
    {
        return $this->withToken($token)->postJson('/api/v1/transactions', array_merge(['transaction_date' => now()->toDateTimeString()], $data));
    }

    private function assertAccountBalance(string $token, int $accountId, string $expected): void
    {
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/accounts/{$accountId}")
            ->assertOk()
            ->assertJsonPath('data.account.current_balance', $expected);
    }

    private function userWithToken(): array
    {
        $user = User::factory()->create();

        return [$user, $user->createToken('test')->plainTextToken];
    }

    private function account(User $user, string $balance, string $type = 'REGULAR'): Account
    {
        return Account::query()->create(['user_id' => $user->user_id, 'account_name' => fake()->unique()->word(), 'account_type' => $type, 'bank_name' => 'Bank', 'bank_account_number' => fake()->unique()->numerify('########'), 'initial_balance' => $balance, 'status' => 'ACTIVE']);
    }

    private function category(User $user, string $type): Category
    {
        return Category::query()->create(['user_id' => $user->user_id, 'category_name' => fake()->unique()->word(), 'category_type' => $type, 'status' => 'ACTIVE']);
    }
}
