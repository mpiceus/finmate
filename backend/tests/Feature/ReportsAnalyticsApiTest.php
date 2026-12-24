<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\Budget;
use App\Models\Category;
use App\Models\GoalContribution;
use App\Models\RecurringOccurrence;
use App\Models\RecurringSchedule;
use App\Models\SavingGoal;
use App\Models\Transaction;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

class ReportsAnalyticsApiTest extends TestCase
{
    use DatabaseTransactions;

    protected function tearDown(): void
    {
        CarbonImmutable::setTestNow();
        parent::tearDown();
    }

    public function test_cash_flow_is_zero_filled_and_excludes_transfer_cancelled_future_and_other_users(): void
    {
        $this->travelToLocal('2026-11-03');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1000.00');
        $other = User::factory()->create();
        $otherAccount = $this->account($other, '1000.00');
        $this->transaction($account, 'INCOME', '2000.00', '2026-11-01 03:00:00');
        $this->transaction($account, 'EXPENSE', '500.00', '2026-11-01 04:00:00');
        $this->transaction($account, 'TRANSFER', '300.00', '2026-11-02 03:00:00', ['destination_account_id' => $this->account($user, '0.00')->account_id]);
        $this->transaction($account, 'EXPENSE', '90.00', '2026-11-02 03:00:00', ['status' => 'CANCELLED']);
        $this->transaction($account, 'INCOME', '9000.00', '2026-11-04 03:00:00');
        $this->transaction($otherAccount, 'INCOME', '7000.00', '2026-11-01 03:00:00');

        $response = $this->withToken($token)->getJson('/api/v1/reports/cash-flow?date_from=2026-11-01&date_to=2026-11-04&group_by=day')
            ->assertOk()->assertJsonPath('data.total_income', '2000.00')->assertJsonPath('data.total_expense', '500.00')
            ->assertJsonPath('data.net_cash_flow', '1500.00')->assertJsonPath('data.future_dated_transactions', 1)
            ->assertJsonCount(4, 'data.time_series');
        $this->assertSame('0.00', $response->json('data.time_series.1.net_cash_flow'));
        $this->assertSame('0.00', $response->json('data.time_series.3.income'));
    }

    public function test_category_hierarchy_reports_direct_and_aggregate_amount_without_double_counting(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '5000.00');
        $parent = $this->category($user, 'EXPENSE', 'Ăn uống');
        $child = $this->category($user, 'EXPENSE', 'Ăn ngoài', $parent->category_id);
        $this->transaction($account, 'EXPENSE', '1000.00', '2026-11-02 03:00:00', ['category_id' => $child->category_id]);
        $this->transaction($account, 'EXPENSE', '200.00', '2026-11-03 03:00:00', ['category_id' => $parent->category_id]);

        $response = $this->withToken($token)->getJson('/api/v1/reports/categories?date_from=2026-11-01&date_to=2026-11-10&type=EXPENSE')
            ->assertOk()->assertJsonPath('data.total_amount', '1200.00')
            ->assertJsonPath('data.hierarchy.0.direct_amount', '200.00')
            ->assertJsonPath('data.hierarchy.0.aggregate_amount', '1200.00')
            ->assertJsonPath('data.hierarchy.0.children.0.direct_amount', '1000.00');
        $this->assertSame('100.00', $response->json('data.hierarchy.0.percentage'));
    }

    public function test_account_report_separates_transfers_and_reuses_reservation_balances(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $source = $this->account($user, '5000.00');
        $destination = $this->account($user, '0.00');
        $goal = SavingGoal::query()->create(['user_id' => $user->user_id, 'name' => 'Laptop', 'target_amount' => '2000.00', 'start_date' => '2026-11-01', 'deadline' => '2026-12-01', 'status' => 'IN_PROGRESS']);
        GoalContribution::query()->create(['goal_id' => $goal->goal_id, 'account_id' => $source->account_id, 'amount' => '1000.00', 'contribution_date' => '2026-11-02', 'entry_type' => 'CONTRIBUTION']);
        $this->transaction($source, 'INCOME', '1000.00', '2026-11-01 03:00:00');
        $this->transaction($source, 'EXPENSE', '500.00', '2026-11-02 03:00:00');
        $this->transaction($source, 'TRANSFER', '2000.00', '2026-11-03 03:00:00', ['destination_account_id' => $destination->account_id]);

        $response = $this->withToken($token)->getJson('/api/v1/reports/accounts?date_from=2026-11-01&date_to=2026-11-10')->assertOk();
        $sourceRow = collect($response->json('data.accounts'))->firstWhere('account_id', $source->account_id);
        $destinationRow = collect($response->json('data.accounts'))->firstWhere('account_id', $destination->account_id);
        $this->assertSame('1000.00', $sourceRow['income']);
        $this->assertSame('500.00', $sourceRow['expense']);
        $this->assertSame('2500.00', $sourceRow['available_balance']);
        $this->assertSame('500.00', $sourceRow['net_cash_flow']);
        $this->assertSame('2000.00', $sourceRow['transfer_out']);
        $this->assertSame('1000.00', $sourceRow['reserved_balance']);
        $this->assertSame('3500.00', $sourceRow['current_balance']);
        $this->assertSame('2000.00', $destinationRow['transfer_in']);
    }

    public function test_budget_and_goal_reports_reuse_existing_summaries_and_actual_history(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '5000.00');
        $expense = $this->category($user, 'EXPENSE', 'Chi tiêu');
        Budget::query()->create(['user_id' => $user->user_id, 'name' => 'November', 'limit_amount' => '5000.00', 'start_date' => '2026-11-01', 'end_date' => '2026-11-30', 'alert_threshold' => '80.00', 'status' => 'ACTIVE']);
        $goal = SavingGoal::query()->create(['user_id' => $user->user_id, 'name' => 'Laptop', 'target_amount' => '3000.00', 'start_date' => '2026-11-01', 'deadline' => '2026-11-30', 'status' => 'IN_PROGRESS']);
        $contribution = GoalContribution::query()->create(['goal_id' => $goal->goal_id, 'account_id' => $account->account_id, 'amount' => '1000.00', 'contribution_date' => '2026-11-02', 'entry_type' => 'CONTRIBUTION']);
        GoalContribution::query()->create(['goal_id' => $goal->goal_id, 'account_id' => $account->account_id, 'amount' => '200.00', 'contribution_date' => '2026-11-05', 'entry_type' => 'RELEASE', 'source_contribution_id' => $contribution->contribution_id]);
        $this->transaction($account, 'EXPENSE', '500.00', '2026-11-03 03:00:00', ['category_id' => $expense->category_id]);
        $this->transaction($account, 'EXPENSE', '900.00', '2026-11-20 03:00:00', ['category_id' => $expense->category_id]);

        $this->withToken($token)->getJson('/api/v1/reports/budgets?date_from=2026-11-01&date_to=2026-11-30')
            ->assertOk()->assertJsonPath('data.budgets.0.summary.spent_amount', '500.00')
            ->assertJsonPath('data.budgets.0.summary.total_goal_allocation', '2200.00');
        $goalResponse = $this->withToken($token)->getJson('/api/v1/reports/saving-goals?date_from=2026-11-01&date_to=2026-11-10&group_by=day')
            ->assertOk()->assertJsonPath('data.goals.0.saved_amount', '800.00')
            ->assertJsonPath('data.goals.0.progress_time_series.9.actual_saved', '800.00');
        $this->assertNull($goalResponse->json('data.goals.0.progress_time_series.0.planned_saved'));
    }

    public function test_recurring_report_separates_confirmed_actual_from_pending_forecast(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '5000.00');
        $category = $this->category($user, 'EXPENSE', 'Rent');
        $schedule = RecurringSchedule::query()->create(['account_id' => $account->account_id, 'category_id' => $category->category_id, 'name' => 'Rent', 'transaction_type' => 'EXPENSE', 'amount' => '500.00', 'frequency' => 'MONTHLY', 'start_date' => '2026-11-01', 'next_occurrence' => '2026-11-01', 'status' => 'ACTIVE', 'revision' => 1]);
        $confirmed = $this->occurrence($schedule, '2026-11-01', 'CONFIRMED');
        $this->occurrence($schedule, '2026-11-10', 'PENDING');
        $this->occurrence($schedule, '2026-11-05', 'PENDING');
        $this->occurrence($schedule, '2026-11-20', 'PENDING');
        $this->transaction($account, 'EXPENSE', '500.00', '2026-11-01 03:00:00', ['category_id' => $category->category_id, 'recurring_occurrence_id' => $confirmed->occurrence_id]);

        $response = $this->withToken($token)->getJson('/api/v1/reports/recurring?date_from=2026-11-01&date_to=2026-11-30')
            ->assertOk()->assertJsonPath('data.actual.confirmed_expense', '500.00')
            ->assertJsonPath('data.actual.transaction_count', 1)
            ->assertJsonPath('data.occurrences.due_count', 1)
            ->assertJsonPath('data.occurrences.overdue_count', 1);
        $projected = collect($response->json('data.forecast.events'))->where('kind','PROJECTED');
        $this->assertTrue($projected->contains(fn ($event) => $event['date'] === '2026-11-20' && $event['amount'] === '500.00'));
        $this->assertFalse($projected->contains(fn ($event) => $event['occurrence_id'] === $confirmed->occurrence_id));
    }

    public function test_overview_validation_authentication_and_methods_are_consistent(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $this->account($user, '1000.00');
        $this->withToken($token)->getJson('/api/v1/reports/overview?date_from=2026-11-01&date_to=2026-11-10')
            ->assertOk()->assertJsonPath('data.period_metrics.total_income', '0.00')
            ->assertJsonPath('data.current_snapshot.total_current_balance', '1000.00');
        $this->app['auth']->forgetGuards();
        $this->withHeader('Authorization', '')->getJson('/api/v1/reports/overview')->assertUnauthorized();
        $this->withToken($token)->getJson('/api/v1/reports/cash-flow?group_by=week')->assertUnprocessable();
        $this->withToken($token)->getJson('/api/v1/reports/cash-flow?date_from=2026-11-10&date_to=2026-11-01')->assertUnprocessable();
        $this->withToken($token)->getJson('/api/v1/reports/cash-flow?date_from=not-a-date&date_to=2026-11-01')->assertUnprocessable();
        $this->withToken($token)->postJson('/api/v1/reports/overview')->assertStatus(405);
    }


    public function test_tc_it_rpt_003_aggregate_income_exceeds_single_transaction_precision(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $category = $this->category($user, 'INCOME', 'Income');
        foreach ([$this->account($user, '0.00'), $this->account($user, '0.00')] as $account) {
            $this->transaction($account, 'INCOME', '6000000000000.00', '2026-11-05 03:00:00', ['category_id' => $category->category_id]);
        }
        $this->withToken($token)->getJson('/api/v1/reports/cash-flow?date_from=2026-11-01&date_to=2026-11-10')
            ->assertOk()
            ->assertJsonPath('data.total_income', '12000000000000.00')
            ->assertJsonPath('data.net_cash_flow', '12000000000000.00');
    }

    public function test_tc_it_rpt_004_transaction_at_now_is_not_future(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '0.00');
        $category = $this->category($user, 'INCOME', 'Income');
        $this->transaction($account, 'INCOME', '100000.00', '2026-11-10 05:00:00', ['category_id' => $category->category_id]);
        $this->withToken($token)->getJson('/api/v1/reports/cash-flow?date_from=2026-11-01&date_to=2026-11-11')
            ->assertOk()
            ->assertJsonPath('data.total_income', '100000.00')
            ->assertJsonPath('data.future_dated_transactions', 0);
    }


    public function test_tc_it_rpt_001_omitted_end_does_not_bypass_range_limit(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $this->withToken($token)->getJson('/api/v1/reports/cash-flow?date_from=2010-01-01')
            ->assertUnprocessable();
    }

    public function test_tc_it_rpt_002_start_after_default_end_is_invalid(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $this->withToken($token)->getJson('/api/v1/reports/cash-flow?date_from=2026-11-11')
            ->assertUnprocessable();
    }

    public function test_tc_it_rpt_005_overview_counts_budget_threshold_warning(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '5000000.00');
        $category = $this->category($user, 'EXPENSE', 'Expense');
        Budget::query()->create(['user_id'=>$user->user_id, 'name'=>'November', 'limit_amount'=>'5000000.00', 'start_date'=>'2026-11-01', 'end_date'=>'2026-11-30', 'alert_threshold'=>'80.00', 'status'=>'ACTIVE']);
        $this->transaction($account, 'EXPENSE', '4250000.00', '2026-11-05 03:00:00', ['category_id'=>$category->category_id]);
        $this->withToken($token)->getJson('/api/v1/reports/overview?date_from=2026-11-01&date_to=2026-11-10')
            ->assertOk()->assertJsonPath('data.warning_summary.budget_warnings', 1);
    }


    public function test_tc_it_rpt_006_active_account_snapshot(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $active = $this->account($user, '1000.00');
        $this->account($user, '500.00')->update(['status'=>'INACTIVE']);
        $goal = SavingGoal::query()->create(['user_id'=>$user->user_id,'name'=>'Goal','target_amount'=>'1000.00','start_date'=>'2026-11-01','deadline'=>'2026-12-01','status'=>'IN_PROGRESS']);
        GoalContribution::query()->create(['goal_id'=>$goal->goal_id,'account_id'=>$active->account_id,'amount'=>'200.00','contribution_date'=>'2026-11-02','entry_type'=>'CONTRIBUTION']);
        $this->withToken($token)->getJson('/api/v1/reports/overview')->assertOk()
            ->assertJsonPath('data.current_snapshot.total_current_balance','1000.00')
            ->assertJsonPath('data.current_snapshot.total_reserved_balance','200.00')
            ->assertJsonPath('data.current_snapshot.total_available_balance','800.00');
    }

    public function test_tc_it_rpt_008_empty_snapshot(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $this->withToken($token)->getJson('/api/v1/reports/overview')->assertOk()
            ->assertJsonPath('data.current_snapshot.total_current_balance','0.00')
            ->assertJsonPath('data.current_snapshot.total_reserved_balance','0.00')
            ->assertJsonPath('data.current_snapshot.total_available_balance','0.00');
    }

    public function test_tc_it_rpt_010_excludes_transactions_before_period(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user,'1000.00');
        $this->transaction($account,'INCOME','100.00','2026-10-31 03:00:00');
        $this->transaction($account,'EXPENSE','50.00','2026-10-31 04:00:00');
        $this->transaction($account,'INCOME','200.00','2026-11-05 03:00:00');
        $before = Transaction::query()->where('account_id',$account->account_id)->orderBy('transaction_id')->get()->toArray();
        $this->withToken($token)->getJson('/api/v1/reports/cash-flow?date_from=2026-11-01&date_to=2026-11-10')->assertOk()
            ->assertJsonPath('data.total_income','200.00')->assertJsonPath('data.total_expense','0.00');
        $this->assertSame($before, Transaction::query()->where('account_id',$account->account_id)->orderBy('transaction_id')->get()->toArray());
    }

    public function test_tc_it_rpt_012_negative_net_cash_flow(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user,'1000.00');
        $this->transaction($account,'INCOME','200.00','2026-11-05 03:00:00');
        $this->transaction($account,'EXPENSE','500.00','2026-11-05 04:00:00');
        $this->withToken($token)->getJson('/api/v1/reports/cash-flow')->assertOk()
            ->assertJsonPath('data.net_cash_flow','-300.00');
    }

    public function test_tc_it_rpt_019_category_percentage_precision(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user,'1000.00');
        $a = $this->category($user,'EXPENSE','A');
        $b = $this->category($user,'EXPENSE','B');
        $this->transaction($account,'EXPENSE','2.00','2026-11-05 03:00:00',['category_id'=>$a->category_id]);
        $this->transaction($account,'EXPENSE','1.00','2026-11-05 03:00:00',['category_id'=>$b->category_id]);
        $this->withToken($token)->getJson('/api/v1/reports/categories?type=EXPENSE')->assertOk()
            ->assertJsonPath('data.total_amount','3.00')
            ->assertJsonPath('data.hierarchy.0.percentage','66.66')
            ->assertJsonPath('data.hierarchy.1.percentage','33.33');
    }


    public function test_tc_it_rpt_045_budget_spending_uses_full_budget_period(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user,'5000.00');
        $category = $this->category($user,'EXPENSE','Expense');
        Budget::query()->create(['user_id'=>$user->user_id,'name'=>'November','limit_amount'=>'5000.00','start_date'=>'2026-11-01','end_date'=>'2026-11-30','alert_threshold'=>'80.00','status'=>'ACTIVE']);
        $this->transaction($account,'EXPENSE','500.00','2026-11-02 03:00:00',['category_id'=>$category->category_id]);
        $this->transaction($account,'EXPENSE','200.00','2026-11-06 03:00:00',['category_id'=>$category->category_id]);
        $this->withToken($token)->getJson('/api/v1/reports/budgets?date_from=2026-11-05&date_to=2026-11-10')->assertOk()
            ->assertJsonPath('data.budgets.0.summary.spent_amount','700.00');
    }

    public function test_tc_it_rpt_047_goal_series_carries_opening_balance(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user,'5000.00');
        $goal = SavingGoal::query()->create(['user_id'=>$user->user_id,'name'=>'Goal','target_amount'=>'3000.00','start_date'=>'2026-11-01','deadline'=>'2026-11-30','status'=>'IN_PROGRESS']);
        $first = GoalContribution::query()->create(['goal_id'=>$goal->goal_id,'account_id'=>$account->account_id,'amount'=>'1000.00','contribution_date'=>'2026-11-02','entry_type'=>'CONTRIBUTION']);
        GoalContribution::query()->create(['goal_id'=>$goal->goal_id,'account_id'=>$account->account_id,'amount'=>'300.00','contribution_date'=>'2026-11-06','entry_type'=>'CONTRIBUTION']);
        GoalContribution::query()->create(['goal_id'=>$goal->goal_id,'account_id'=>$account->account_id,'amount'=>'200.00','contribution_date'=>'2026-11-08','entry_type'=>'RELEASE','source_contribution_id'=>$first->contribution_id]);
        $response = $this->withToken($token)->getJson('/api/v1/reports/saving-goals?date_from=2026-11-05&date_to=2026-11-10&group_by=day')->assertOk();
        $this->assertSame(['1000.00','1300.00','1300.00','1100.00','1100.00','1100.00'],array_column($response->json('data.goals.0.progress_time_series'),'actual_saved'));
    }

    public function test_tc_it_rpt_055_no_warnings_for_empty_user(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $this->withToken($token)->getJson('/api/v1/reports/overview')->assertOk()
            ->assertJsonPath('data.warning_summary.budget_warnings',0)
            ->assertJsonPath('data.warning_summary.goal_warnings',0)
            ->assertJsonPath('data.warning_summary.recurring_deficit_warnings',0)
            ->assertJsonPath('data.warning_summary.reservation_shortfalls',0);
    }

    public function test_tc_it_rpt_057_invalid_token(): void
    {
        $this->withToken('invalid-rpt-token')->getJson('/api/v1/reports/overview')->assertUnauthorized();
    }

    public function test_tc_it_rpt_058_revoked_token(): void
    {
        [$user, $token] = $this->userWithToken();
        $user->tokens()->delete();
        $this->withToken($token)->getJson('/api/v1/reports/overview')->assertUnauthorized();
    }


    public function test_tc_it_rpt_022_local_day_boundaries(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'0.00');
        foreach ([['10.00','2026-10-31 17:00:00'],['20.00','2026-11-02 16:59:59'],['40.00','2026-11-02 17:00:00']] as [$amount,$date]) {
            $this->transaction($account,'INCOME',$amount,$date);
        }
        $this->withToken($token)->getJson('/api/v1/reports/cash-flow?date_from=2026-11-01&date_to=2026-11-02')->assertOk()
            ->assertJsonPath('data.total_income','30.00')->assertJsonCount(2,'data.time_series')
            ->assertJsonPath('data.time_series.0.income','10.00')->assertJsonPath('data.time_series.1.income','20.00');
    }

    public function test_tc_it_rpt_014_future_only_period(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user,$token]=$this->userWithToken();
        $this->transaction($this->account($user,'0.00'),'INCOME','500.00','2026-11-11 03:00:00');
        $this->withToken($token)->getJson('/api/v1/reports/cash-flow?date_from=2026-11-11&date_to=2026-11-12')->assertOk()
            ->assertJsonPath('data.total_income','0.00')->assertJsonPath('data.total_expense','0.00')
            ->assertJsonPath('data.net_cash_flow','0.00')->assertJsonPath('data.future_dated_transactions',1);
    }

    public function test_tc_it_rpt_040_inactive_account_history(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'0.00');
        $this->transaction($account,'INCOME','100.00','2026-11-05 03:00:00');
        $account->update(['status'=>'INACTIVE']);
        $response=$this->withToken($token)->getJson('/api/v1/reports/accounts')->assertOk();
        $row=collect($response->json('data.accounts'))->firstWhere('account_id',$account->account_id);
        $this->assertNotNull($row);
        $this->assertSame('100.00',$row['income']);
    }

    public function test_tc_it_rpt_054_reservation_shortfall_warning(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'100.00');
        $goal=SavingGoal::query()->create(['user_id'=>$user->user_id,'name'=>'Goal','target_amount'=>'1000.00','start_date'=>'2026-11-01','deadline'=>'2026-12-01','status'=>'IN_PROGRESS']);
        GoalContribution::query()->create(['goal_id'=>$goal->goal_id,'account_id'=>$account->account_id,'amount'=>'200.00','contribution_date'=>'2026-11-02','entry_type'=>'CONTRIBUTION']);
        $this->withToken($token)->getJson('/api/v1/reports/overview')->assertOk()->assertJsonPath('data.warning_summary.reservation_shortfalls',1);
    }


    public function test_tc_it_rpt_059_all_reports_isolate_users(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user,$token]=$this->userWithToken();
        $other=User::factory()->create();
        foreach ([[$user,'100.00','A'],[$other,'900.00','B']] as [$owner,$amount,$name]) {
            $account=$this->account($owner,'1000.00');
            $category=$this->category($owner,'EXPENSE','Category '.$name);
            $budget=Budget::query()->create(['user_id'=>$owner->user_id,'name'=>'Budget '.$name,'limit_amount'=>'5000.00','start_date'=>'2026-11-01','end_date'=>'2026-11-30','alert_threshold'=>'80.00','status'=>'ACTIVE']);
            $goal=SavingGoal::query()->create(['user_id'=>$owner->user_id,'name'=>'Goal '.$name,'target_amount'=>'3000.00','start_date'=>'2026-11-01','deadline'=>'2026-11-30','status'=>'IN_PROGRESS']);
            $schedule=RecurringSchedule::query()->create(['account_id'=>$account->account_id,'category_id'=>$category->category_id,'name'=>'Schedule '.$name,'transaction_type'=>'EXPENSE','amount'=>$amount,'frequency'=>'MONTHLY','start_date'=>'2026-11-01','next_occurrence'=>'2026-11-01','status'=>'ACTIVE','revision'=>1]);
            $confirmed=$this->occurrence($schedule,'2026-11-01','CONFIRMED');
            $this->transaction($account,'EXPENSE',$amount,'2026-11-01 03:00:00',['category_id'=>$category->category_id,'recurring_occurrence_id'=>$confirmed->occurrence_id]);
            $this->occurrence($schedule,'2026-11-10','PENDING');
            if ($name==='A') {
                $ids=[$account->account_id,$category->category_id,$budget->budget_id,$goal->goal_id];
            }
        }
        $base='/api/v1/reports/';
        $this->withToken($token)->getJson($base.'overview')->assertOk()->assertJsonPath('data.period_metrics.total_expense','100.00')->assertJsonPath('data.current_snapshot.total_current_balance','900.00')->assertJsonPath('data.current_snapshot.active_budgets',1)->assertJsonPath('data.current_snapshot.active_saving_goals',1);
        $this->withToken($token)->getJson($base.'cash-flow')->assertOk()->assertJsonPath('data.total_expense','100.00');
        $this->withToken($token)->getJson($base.'categories')->assertOk()->assertJsonCount(1,'data.hierarchy')->assertJsonPath('data.hierarchy.0.category_id',$ids[1])->assertJsonPath('data.total_amount','100.00');
        $this->withToken($token)->getJson($base.'accounts')->assertOk()->assertJsonCount(1,'data.accounts')->assertJsonPath('data.accounts.0.account_id',$ids[0])->assertJsonPath('data.accounts.0.expense','100.00');
        $this->withToken($token)->getJson($base.'budgets')->assertOk()->assertJsonCount(1,'data.budgets')->assertJsonPath('data.budgets.0.budget_id',$ids[2])->assertJsonPath('data.budgets.0.summary.spent_amount','100.00');
        $this->withToken($token)->getJson($base.'saving-goals')->assertOk()->assertJsonCount(1,'data.goals')->assertJsonPath('data.goals.0.goal_id',$ids[3]);
        $recurring = $this->withToken($token)->getJson($base.'recurring')->assertOk()->assertJsonPath('data.actual.confirmed_expense','100.00')->assertJsonPath('data.actual.transaction_count',1)->assertJsonPath('data.occurrences.due_count',1);
        $this->assertNotEmpty($recurring->json('data.forecast.events'));
        foreach ($recurring->json('data.forecast.events') as $event) {
            $this->assertSame($ids[0], $event['account_id']);
        }
    }


    public function test_tc_it_rpt_021_income_category_report(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'1000.00');
        $income=$this->category($user,'INCOME','Income');
        $expense=$this->category($user,'EXPENSE','Expense');
        $this->transaction($account,'INCOME','200.00','2026-11-05 03:00:00',['category_id'=>$income->category_id]);
        $this->transaction($account,'EXPENSE','100.00','2026-11-05 04:00:00',['category_id'=>$expense->category_id]);
        $this->withToken($token)->getJson('/api/v1/reports/categories?type=INCOME')->assertOk()->assertJsonPath('data.total_amount','200.00')->assertJsonCount(1,'data.hierarchy')->assertJsonPath('data.hierarchy.0.category_id',$income->category_id);
    }

    public function test_tc_it_rpt_036_explicit_range_above_limit(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user,$token]=$this->userWithToken();
        $this->withToken($token)->getJson('/api/v1/reports/cash-flow?date_from=2016-01-01&date_to=2026-01-09&group_by=year')->assertUnprocessable();
    }


    public function test_tc_it_rpt_046_goal_progress(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'5000.00');
        $goal=SavingGoal::query()->create(['user_id'=>$user->user_id,'name'=>'Goal','target_amount'=>'2000.00','start_date'=>'2026-11-01','deadline'=>'2026-11-30','status'=>'IN_PROGRESS']);
        GoalContribution::query()->create(['goal_id'=>$goal->goal_id,'account_id'=>$account->account_id,'amount'=>'500.00','contribution_date'=>'2026-11-02','entry_type'=>'CONTRIBUTION']);
        $this->withToken($token)->getJson('/api/v1/reports/saving-goals')->assertOk()->assertJsonPath('data.goals.0.saved_amount','500.00')->assertJsonPath('data.goals.0.progress_percentage','25.00')->assertJsonPath('data.goals.0.status','IN_PROGRESS');
    }

    public function test_tc_it_rpt_049_completed_goal_after_release(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'5000.00');
        $goal=SavingGoal::query()->create(['user_id'=>$user->user_id,'name'=>'Goal','target_amount'=>'2000.00','start_date'=>'2026-11-01','deadline'=>'2026-11-30','status'=>'IN_PROGRESS']);
        $entry=GoalContribution::query()->create(['goal_id'=>$goal->goal_id,'account_id'=>$account->account_id,'amount'=>'2000.00','contribution_date'=>'2026-11-02','entry_type'=>'CONTRIBUTION']);
        GoalContribution::query()->create(['goal_id'=>$goal->goal_id,'account_id'=>$account->account_id,'amount'=>'2000.00','contribution_date'=>'2026-11-05','entry_type'=>'RELEASE','source_contribution_id'=>$entry->contribution_id]);
        $goal->update(['status'=>'COMPLETED']);
        $this->withToken($token)->getJson('/api/v1/reports/saving-goals')->assertOk()->assertJsonPath('data.goals.0.saved_amount','0.00')->assertJsonPath('data.goals.0.progress_percentage','100.00');
    }

    public function test_tc_it_rpt_052_overdue_goal_warning(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user,$token]=$this->userWithToken();
        SavingGoal::query()->create(['user_id'=>$user->user_id,'name'=>'Overdue','target_amount'=>'2000.00','start_date'=>'2026-11-01','deadline'=>'2026-11-09','status'=>'IN_PROGRESS']);
        $this->withToken($token)->getJson('/api/v1/reports/overview')->assertOk()->assertJsonPath('data.warning_summary.goal_warnings',1);
    }

    public function test_tc_it_rpt_053_recurring_deficit_warning(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'100.00');
        $category=$this->category($user,'EXPENSE','Rent');
        $schedule=RecurringSchedule::query()->create(['account_id'=>$account->account_id,'category_id'=>$category->category_id,'name'=>'Rent','transaction_type'=>'EXPENSE','amount'=>'500.00','frequency'=>'MONTHLY','start_date'=>'2026-11-11','next_occurrence'=>'2026-11-11','status'=>'ACTIVE','revision'=>1]);
        $this->occurrence($schedule,'2026-11-11','PENDING');
        $response=$this->withToken($token)->getJson('/api/v1/reports/overview')->assertOk();
        $this->assertGreaterThanOrEqual(1,$response->json('data.warning_summary.recurring_deficit_warnings'));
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

    private function category(User $user, string $type, string $name, ?int $parent = null): Category
    {
        return Category::query()->create(['user_id' => $user->user_id, 'category_name' => $name, 'category_type' => $type, 'status' => 'ACTIVE', 'parent_category_id' => $parent]);
    }

    private function transaction(Account $account, string $type, string $amount, string $date, array $overrides = []): Transaction
    {
        return Transaction::query()->create(array_merge(['account_id' => $account->account_id, 'transaction_type' => $type, 'amount' => $amount, 'transaction_date' => $date, 'status' => 'COMPLETED'], $overrides));
    }

    private function occurrence(RecurringSchedule $schedule, string $date, string $status): RecurringOccurrence
    {
        return RecurringOccurrence::query()->create(['schedule_id' => $schedule->schedule_id, 'occurrence_date' => $date, 'status' => $status, 'schedule_revision' => 1,
            'snapshot_name' => $schedule->name, 'snapshot_type' => $schedule->transaction_type, 'snapshot_amount' => $schedule->amount,
            'snapshot_account_id' => $schedule->account_id, 'snapshot_category_id' => $schedule->category_id]);
    }

    private function travelToLocal(string $date): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse($date.' 12:00:00', config('finmate.business_timezone')));
    }
}
