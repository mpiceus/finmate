<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\Budget;
use App\Models\Category;
use App\Models\Transaction;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

class BudgetApiTest extends TestCase
{
    use DatabaseTransactions;

    public function test_user_can_create_list_filter_show_and_update_budget(): void
    {
        [$user, $token] = $this->userWithToken();
        $created = $this->withToken($token)->postJson('/api/v1/budgets', $this->payload())
            ->assertCreated()->assertJsonPath('data.budget.alert_threshold', '80.00')
            ->assertJsonPath('data.budget.summary.spent_amount', '0.00');
        $id = $created->json('data.budget.budget_id');

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/budgets?status=ACTIVE&date_from=2026-01-15&date_to=2026-01-20&sort=name&direction=asc')
            ->assertOk()->assertJsonPath('data.pagination.total', 1)->assertJsonPath('data.budgets.0.budget_id', $id);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/budgets/{$id}")->assertOk()->assertJsonMissingPath('data.budget.user_id');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/budgets/{$id}", [
            'name' => '  Ngân sách mới  ', 'limit_amount' => '2000.00', 'alert_threshold' => '75.50',
        ])->assertOk()->assertJsonPath('data.budget.name', 'Ngân sách mới')
            ->assertJsonPath('data.budget.alert_threshold', '75.50');
        $this->assertSame($user->user_id, Budget::query()->findOrFail($id)->user_id);
    }

    public function test_validation_rejects_invalid_and_protected_fields(): void
    {
        [, $token] = $this->userWithToken();
        $this->withToken($token)->postJson('/api/v1/budgets', [
            'name' => ' ', 'limit_amount' => '0', 'start_date' => '2026-02-01', 'end_date' => '2026-01-01',
            'alert_threshold' => '101', 'status' => 'INACTIVE', 'user_id' => 999, 'spent_amount' => '10',
        ])->assertUnprocessable()->assertJsonValidationErrors([
            'name', 'limit_amount', 'end_date', 'alert_threshold', 'status', 'user_id', 'spent_amount',
        ]);

        $budget = Budget::query()->create([...$this->payload(), 'user_id' => User::query()->latest('user_id')->value('user_id'), 'status' => 'INACTIVE']);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/budgets/{$budget->budget_id}", ['start_date' => '2026-03-01'])
            ->assertUnprocessable()->assertJsonValidationErrors('end_date');
    }

    public function test_active_periods_cannot_overlap_but_inactive_periods_can(): void
    {
        [$user, $token] = $this->userWithToken();
        $first = $this->withToken($token)->postJson('/api/v1/budgets', $this->payload())->assertCreated()->json('data.budget.budget_id');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson('/api/v1/budgets', $this->payload(['start_date' => '2026-01-31', 'end_date' => '2026-02-28']))->assertConflict();

        Budget::query()->whereKey($first)->update(['status' => 'INACTIVE']);
        $this->app['auth']->forgetGuards();
        $second = $this->withToken($token)->postJson('/api/v1/budgets', $this->payload(['start_date' => '2026-01-15', 'end_date' => '2026-02-15']))
            ->assertCreated()->json('data.budget.budget_id');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/budgets/{$first}", ['status' => 'ACTIVE'])->assertConflict();

        [$other, $otherToken] = $this->userWithToken();
        $this->app['auth']->forgetGuards();
        $this->withToken($otherToken)->postJson('/api/v1/budgets', $this->payload())->assertCreated();
        $this->assertSame(1, Budget::query()->where('user_id', $other->user_id)->count());
        $this->assertDatabaseHas('budgets', ['budget_id' => $second, 'user_id' => $user->user_id]);
    }

    public function test_delete_deactivates_and_history_summary_remains_available(): void
    {
        [$user, $token] = $this->userWithToken();
        $id = $this->withToken($token)->postJson('/api/v1/budgets', $this->payload())->json('data.budget.budget_id');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->deleteJson("/api/v1/budgets/{$id}")->assertNoContent();
        $this->assertDatabaseHas('budgets', ['budget_id' => $id, 'status' => 'INACTIVE']);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/budgets/{$id}/summary")->assertOk()->assertJsonPath('data.summary.warning_status', 'NORMAL');
        $this->assertSame(1, Budget::query()->where('user_id', $user->user_id)->count());
    }

    public function test_summary_counts_only_completed_expenses_in_budget_period(): void
    {
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '10000.00');
        $expense = $this->category($user, 'EXPENSE');
        $income = $this->category($user, 'INCOME');
        $id = $this->withToken($token)->postJson('/api/v1/budgets', $this->payload(['limit_amount' => '1000.00', 'alert_threshold' => '50']))->json('data.budget.budget_id');

        $this->transaction($account, $expense, 'EXPENSE', '499.99', '2025-12-31 17:00:00');
        $this->transaction($account, $expense, 'EXPENSE', '0.01', '2026-01-31 16:59:59');
        $this->transaction($account, $expense, 'EXPENSE', '100.00', '2026-01-31 17:00:00');
        $this->transaction($account, $expense, 'EXPENSE', '200.00', '2026-01-15 00:00:00', 'CANCELLED');
        $this->transaction($account, $income, 'INCOME', '900.00', '2026-01-15 00:00:00');

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/budgets/{$id}/summary")->assertOk()
            ->assertJsonPath('data.summary.limit_amount', '1000.00')
            ->assertJsonPath('data.summary.spent_amount', '500.00')
            ->assertJsonPath('data.summary.remaining_amount', '500.00')
            ->assertJsonPath('data.summary.usage_percentage', '50.00')
            ->assertJsonPath('data.summary.warning_status', 'WARNING');
    }

    public function test_summary_reflects_transaction_create_update_and_cancel_without_stored_spent(): void
    {
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '5000.00');
        $category = $this->category($user, 'EXPENSE');
        $id = $this->withToken($token)->postJson('/api/v1/budgets', $this->payload(['limit_amount' => '1000.00']))->json('data.budget.budget_id');
        $transaction = $this->postExpense($token, $account, $category, '900.00', '2026-01-10 12:00:00')->assertCreated()->json('data.transaction.transaction_id');
        $this->assertSummary($token, $id, '900.00', 'WARNING');

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/transactions/{$transaction}", ['amount' => '1100.00'])->assertOk();
        $this->assertSummary($token, $id, '1100.00', 'EXCEEDED', '-100.00');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->deleteJson("/api/v1/transactions/{$transaction}")->assertNoContent();
        $this->assertSummary($token, $id, '0.00', 'NORMAL');
        $this->assertFalse(Schema::hasColumn('budgets', 'spent_amount'));
    }

    public function test_pending_recurring_occurrence_is_excluded_until_confirmation(): void
    {
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1000.00');
        $category = $this->category($user, 'EXPENSE');
        $budget = $this->withToken($token)->postJson('/api/v1/budgets', $this->payload())->json('data.budget.budget_id');
        $this->app['auth']->forgetGuards();
        $schedule = $this->withToken($token)->postJson('/api/v1/recurring-schedules', [
            'account_id' => $account->account_id, 'category_id' => $category->category_id, 'name' => 'Định kỳ',
            'transaction_type' => 'EXPENSE', 'amount' => '100.00', 'frequency' => 'MONTHLY', 'start_date' => '2026-01-15',
        ])->assertCreated()->json('data.schedule.schedule_id');
        $occurrence = DB::table('recurring_occurrences')->where('schedule_id', $schedule)->value('occurrence_id');
        $this->assertSummary($token, $budget, '0.00', 'NORMAL');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$occurrence}/confirmation", ['transaction_date' => '2026-01-15 12:00:00'])->assertCreated();
        $this->assertSummary($token, $budget, '100.00', 'NORMAL');
    }

    public function test_authorization_ownership_and_http_methods(): void
    {
        [$user, $token] = $this->userWithToken();
        [, $otherToken] = $this->userWithToken();
        $budget = Budget::query()->create([...$this->payload(), 'user_id' => $user->user_id, 'status' => 'ACTIVE']);
        $this->getJson('/api/v1/budgets')->assertUnauthorized();
        $this->app['auth']->forgetGuards();
        $this->withToken($otherToken)->getJson("/api/v1/budgets/{$budget->budget_id}")->assertNotFound();
        $this->app['auth']->forgetGuards();
        $this->withToken($otherToken)->patchJson("/api/v1/budgets/{$budget->budget_id}", ['name' => 'Hack'])->assertNotFound();
        $this->app['auth']->forgetGuards();
        $this->withToken($otherToken)->deleteJson("/api/v1/budgets/{$budget->budget_id}")->assertNotFound();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->putJson("/api/v1/budgets/{$budget->budget_id}", [])->assertMethodNotAllowed();
    }

    private function payload(array $overrides = []): array
    {
        return array_merge(['name' => 'Tháng 1', 'limit_amount' => '1000.00', 'start_date' => '2026-01-01', 'end_date' => '2026-01-31'], $overrides);
    }

    private function userWithToken(): array
    {
        $user = User::factory()->create();

        return [$user, $user->createToken('test')->plainTextToken];
    }

    private function account(User $user, string $balance): Account
    {
        return Account::query()->create(['user_id' => $user->user_id, 'account_name' => fake()->unique()->word(), 'account_type' => 'REGULAR', 'bank_name' => 'Bank', 'bank_account_number' => fake()->unique()->numerify('########'), 'initial_balance' => $balance, 'status' => 'ACTIVE']);
    }

    private function category(User $user, string $type): Category
    {
        return Category::query()->create(['user_id' => $user->user_id, 'category_name' => fake()->unique()->word(), 'category_type' => $type, 'status' => 'ACTIVE']);
    }

    private function transaction(Account $account, Category $category, string $type, string $amount, string $date, string $status = 'COMPLETED'): Transaction
    {
        return Transaction::query()->create(['account_id' => $account->account_id, 'category_id' => $category->category_id, 'transaction_type' => $type, 'amount' => $amount, 'transaction_date' => $date, 'status' => $status]);
    }

    private function postExpense(string $token, Account $account, Category $category, string $amount, string $date)
    {
        $this->app['auth']->forgetGuards();

        return $this->withToken($token)->postJson('/api/v1/transactions', ['account_id' => $account->account_id, 'category_id' => $category->category_id, 'transaction_type' => 'EXPENSE', 'amount' => $amount, 'transaction_date' => $date]);
    }

    private function assertSummary(string $token, int $budget, string $spent, string $warning, ?string $remaining = null): void
    {
        $this->app['auth']->forgetGuards();
        $response = $this->withToken($token)->getJson("/api/v1/budgets/{$budget}/summary")->assertOk()
            ->assertJsonPath('data.summary.spent_amount', $spent)->assertJsonPath('data.summary.warning_status', $warning);
        if ($remaining !== null) {
            $response->assertJsonPath('data.summary.remaining_amount', $remaining);
        }
    }

    public function test_tc_it_bud_069(): void
    {
        \Carbon\CarbonImmutable::setTestNow(\Carbon\CarbonImmutable::parse('2026-12-22 12:00:00','Asia/Ho_Chi_Minh'));
        try {
            [$u,$token]=$this->userWithToken();
            $a=$this->account($u,'10000000.00'); $c=$this->category($u,'EXPENSE');
            $id=$this->withToken($token)->postJson('/api/v1/budgets',$this->payload(['limit_amount'=>'5000000.00','start_date'=>'2026-12-01','end_date'=>'2026-12-31']))->assertCreated()->json('data.budget.budget_id');
            $txn=$this->postExpense($token,$a,$c,'500000.00','2026-12-10 12:00:00')->assertCreated()->json('data.transaction.transaction_id');
            $steps=[
                [null,'500000.00','4500000.00','10.00','NORMAL','450000.00'],
                [['amount'=>'4500000.00'],'4500000.00','500000.00','90.00','WARNING','50000.00'],
                [['amount'=>'200000.00'],'200000.00','4800000.00','4.00','NORMAL','480000.00'],
                [['transaction_date'=>'2026-11-30 12:00:00'],'0.00','5000000.00','0.00','NORMAL','500000.00'],
                [['transaction_date'=>'2026-12-10 12:00:00'],'200000.00','4800000.00','4.00','NORMAL','480000.00'],
                ['delete','0.00','5000000.00','0.00','NORMAL','500000.00'],
            ];
            foreach($steps as [$change,$spent,$remaining,$usage,$warning,$daily]){
                $this->app['auth']->forgetGuards();
                if($change==='delete') $this->withToken($token)->deleteJson("/api/v1/transactions/{$txn}")->assertNoContent();
                elseif($change!==null) $this->withToken($token)->patchJson("/api/v1/transactions/{$txn}",$change)->assertOk();
                $this->app['auth']->forgetGuards();
                $this->withToken($token)->getJson("/api/v1/budgets/{$id}/summary")->assertOk()->assertJsonPath('data.summary.spent_amount',$spent)->assertJsonPath('data.summary.remaining_amount',$remaining)->assertJsonPath('data.summary.usage_percentage',$usage)->assertJsonPath('data.summary.warning_status',$warning)->assertJsonPath('data.summary.daily_spending_capacity',$daily);
            }
        } finally { \Carbon\CarbonImmutable::setTestNow(); }
    }

    public function test_tc_it_bud_071(): void
    {
        \Carbon\CarbonImmutable::setTestNow(\Carbon\CarbonImmutable::parse('2026-12-22 12:00:00','Asia/Ho_Chi_Minh'));
        try {
            [$u,$token]=$this->userWithToken();
            $a=$this->account($u,'10000000.00'); $c=$this->category($u,'EXPENSE');
            $id=$this->withToken($token)->postJson('/api/v1/budgets',$this->payload(['limit_amount'=>'5000000.00','start_date'=>'2026-12-01','end_date'=>'2026-12-31']))->assertCreated()->json('data.budget.budget_id');
            $this->app['auth']->forgetGuards();
            $schedule=$this->withToken($token)->postJson('/api/v1/recurring-schedules',['account_id'=>$a->account_id,'category_id'=>$c->category_id,'name'=>'Recurring','transaction_type'=>'EXPENSE','amount'=>'100000.00','frequency'=>'MONTHLY','start_date'=>'2026-12-15'])->assertCreated()->json('data.schedule.schedule_id');
            $occ=DB::table('recurring_occurrences')->where('schedule_id',$schedule)->value('occurrence_id');
            $this->assertNotNull($occ);
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->getJson("/api/v1/budgets/{$id}/summary")->assertOk()->assertJsonPath('data.summary.spent_amount','0.00')->assertJsonPath('data.summary.remaining_effective_budget','5000000.00');
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$occ}/confirmation",['transaction_date'=>'2026-12-15 12:00:00'])->assertCreated();
            for($i=0;$i<2;$i++){
                $this->app['auth']->forgetGuards();
                $this->withToken($token)->getJson("/api/v1/budgets/{$id}/summary")->assertOk()->assertJsonPath('data.summary.spent_amount','100000.00')->assertJsonPath('data.summary.remaining_effective_budget','4900000.00');
            }
        } finally { \Carbon\CarbonImmutable::setTestNow(); }
    }

    public function test_tc_it_bud_106(): void
    {
        \Carbon\CarbonImmutable::setTestNow(\Carbon\CarbonImmutable::parse('2026-12-22 12:00:00','Asia/Ho_Chi_Minh'));
        try {
            [$u,$token]=$this->userWithToken();
            $a=$this->account($u,'7000000000000.00'); $b=$this->account($u,'7000000000000.00'); $c=$this->category($u,'EXPENSE');
            $id=$this->withToken($token)->postJson('/api/v1/budgets',$this->payload(['limit_amount'=>'9999999999999.99','start_date'=>'2026-12-01','end_date'=>'2026-12-31']))->assertCreated()->json('data.budget.budget_id');
            foreach([$a,$b] as $account) $this->postExpense($token,$account,$c,'6000000000000.00','2026-12-10 12:00:00')->assertCreated();
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->getJson("/api/v1/budgets/{$id}/summary")->assertOk()->assertJsonPath('data.summary.spent_amount','12000000000000.00')->assertJsonPath('data.summary.remaining_amount','-2000000000000.01')->assertJsonPath('data.summary.usage_percentage','120.00')->assertJsonPath('data.summary.warning_status','EXCEEDED')->assertJsonPath('data.summary.daily_spending_capacity','-200000000000.00');
        } finally { \Carbon\CarbonImmutable::setTestNow(); }
    }

    public function test_tc_it_bud_065(): void
    {
        \Carbon\CarbonImmutable::setTestNow(\Carbon\CarbonImmutable::parse('2026-12-22 12:00:00','Asia/Ho_Chi_Minh'));
        try {
            [$u,$token]=$this->userWithToken();
            $a=$this->account($u,'10000000.00'); $b=$this->account($u,'1000000.00');
            $id=$this->withToken($token)->postJson('/api/v1/budgets',$this->payload(['limit_amount'=>'5000000.00','start_date'=>'2026-12-01','end_date'=>'2026-12-31']))->assertCreated()->json('data.budget.budget_id');
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->postJson('/api/v1/transactions',['account_id'=>$a->account_id,'destination_account_id'=>$b->account_id,'category_id'=>null,'transaction_type'=>'TRANSFER','amount'=>'1000000.00','transaction_date'=>'2026-12-10 12:00:00'])->assertCreated();
            $this->assertSummary($token,$id,'0.00','NORMAL','5000000.00');
        } finally { \Carbon\CarbonImmutable::setTestNow(); }
    }
}
