<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\Budget;
use App\Models\Category;
use App\Models\GoalContribution;
use App\Models\SavingGoal;
use App\Models\Transaction;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

class SavingGoalApiTest extends TestCase
{
    use DatabaseTransactions;

    protected function tearDown(): void
    {
        CarbonImmutable::setTestNow();
        parent::tearDown();
    }

    public function test_crud_nullable_deadline_validation_and_ownership(): void
    {
        [$user, $token] = $this->userWithToken();
        [, $otherToken] = $this->userWithToken();
        $created = $this->withToken($token)->postJson('/api/v1/saving-goals', $this->goalPayload(['deadline' => null]))
            ->assertCreated()->assertJsonPath('data.goal.deadline', null)->assertJsonPath('data.goal.summary.required_daily_saving', null);
        $id = $created->json('data.goal.goal_id');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/saving-goals?status=IN_PROGRESS')->assertOk()->assertJsonPath('data.pagination.total', 1);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/saving-goals/{$id}", ['name' => '  Laptop mới ', 'deadline' => '2027-12-31'])
            ->assertOk()->assertJsonPath('data.goal.name', 'Laptop mới');
        $this->app['auth']->forgetGuards();
        $this->withToken($otherToken)->getJson("/api/v1/saving-goals/{$id}")->assertNotFound();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson('/api/v1/saving-goals', $this->goalPayload(['target_amount' => 0, 'deadline' => '2025-01-01', 'status' => 'COMPLETED']))
            ->assertUnprocessable()->assertJsonValidationErrors(['target_amount', 'deadline', 'status']);
        $this->assertSame($user->user_id, SavingGoal::query()->findOrFail($id)->user_id);
    }

    public function test_contributions_from_multiple_accounts_reserve_without_changing_current_balance(): void
    {
        [$user, $token] = $this->userWithToken();
        $a = $this->account($user, '1200.00');
        $b = $this->account($user, '800.00');
        $goal = $this->createGoal($token, ['target_amount' => '2000.00']);
        $this->contribute($token, $goal, $a, '1200.00')->assertCreated();
        $this->contribute($token, $goal, $b, '800.00')->assertCreated()->assertJsonPath('data.goal_summary.target_reached', true);

        $this->app['auth']->forgetGuards();
        $response = $this->withToken($token)->getJson('/api/v1/saving-goals/reservations')->assertOk();
        $rows = collect($response->json('data.accounts'))->keyBy('account_id');
        $this->assertSame('1200.00', $rows[$a->account_id]['current_balance']);
        $this->assertSame('1200.00', $rows[$a->account_id]['reserved_balance']);
        $this->assertSame('0.00', $rows[$a->account_id]['available_balance']);
        $this->assertSame('2000.00', SavingGoal::query()->findOrFail($goal)->target_amount);
        $this->assertSame(0, Transaction::query()->count());
    }

    public function test_contribution_rejects_insufficient_available_inactive_foreign_and_target_overflow(): void
    {
        [$user, $token] = $this->userWithToken();
        [$other] = $this->userWithToken();
        $account = $this->account($user, '100.00');
        $foreign = $this->account($other, '1000.00');
        $goal = $this->createGoal($token, ['target_amount' => '150.00']);
        $this->contribute($token, $goal, $account, '80.00')->assertCreated();
        $this->contribute($token, $goal, $account, '30.00')->assertConflict();
        $this->contribute($token, $goal, $foreign, '10.00')->assertUnprocessable();
        Account::query()->whereKey($account->account_id)->update(['status' => 'INACTIVE']);
        $this->contribute($token, $goal, $account, '10.00')->assertUnprocessable();
        Account::query()->whereKey($account->account_id)->update(['status' => 'ACTIVE', 'initial_balance' => '1000.00']);
        $this->contribute($token, $goal, $account, '80.00')->assertConflict();
    }

    public function test_partial_and_full_release_preserve_history_and_recalculate_goal(): void
    {
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1000.00');
        $goal = $this->createGoal($token, ['target_amount' => '1000.00']);
        $source = $this->contribute($token, $goal, $account, '500.00')->json('data.contribution.contribution_id');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/contributions/{$source}/releases", ['amount' => '200.00'])
            ->assertCreated()->assertJsonPath('data.goal_summary.saved_amount', '300.00');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/contributions/{$source}/releases", ['amount' => '301.00'])->assertConflict();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/contributions/{$source}/releases", ['amount' => '300.00'])->assertCreated();
        $this->assertSame(3, GoalContribution::query()->where('goal_id', $goal)->count());
        $this->assertSame(0, Transaction::query()->count());
    }

    public function test_real_expense_can_create_reservation_shortfall_without_reducing_contribution(): void
    {
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1000.00');
        $category = $this->category($user);
        $goal = $this->createGoal($token, ['target_amount' => '500.00']);
        $this->contribute($token, $goal, $account, '500.00')->assertCreated();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson('/api/v1/transactions', [
            'account_id' => $account->account_id, 'category_id' => $category->category_id, 'transaction_type' => 'EXPENSE',
            'amount' => '800.00', 'transaction_date' => now()->toDateTimeString(),
        ])->assertCreated()->assertJsonPath('data.reservation_warnings.0.reservation_shortfall', '300.00');
        $this->assertSame('500.00', GoalContribution::query()->where('goal_id', $goal)->where('entry_type', 'CONTRIBUTION')->value('amount'));
    }

    public function test_completion_creates_expenses_atomically_releases_all_and_is_idempotent(): void
    {
        [$user, $token] = $this->userWithToken();
        $a = $this->account($user, '1200.00');
        $b = $this->account($user, '800.00');
        $category = $this->category($user);
        $goal = $this->createGoal($token, ['target_amount' => '2000.00']);
        $this->contribute($token, $goal, $a, '1200.00');
        $this->contribute($token, $goal, $b, '800.00');
        $payload = ['expenses' => [
            ['account_id' => $a->account_id, 'category_id' => $category->category_id, 'amount' => '1000.00'],
            ['account_id' => $b->account_id, 'category_id' => $category->category_id, 'amount' => '800.00'],
        ]];
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/completion", $payload)->assertCreated()
            ->assertJsonPath('data.goal.status', 'COMPLETED')
            ->assertJsonPath('data.goal.summary.planning_status', 'COMPLETED')
            ->assertJsonPath('data.goal.summary.budget_allocations', []);
        $this->assertSame(2, Transaction::query()->where('saving_goal_id', $goal)->count());
        $this->assertSame(4, GoalContribution::query()->where('goal_id', $goal)->count());
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/completion", $payload)->assertOk();
        $this->assertSame(2, Transaction::query()->where('saving_goal_id', $goal)->count());
        $transaction = Transaction::query()->where('saving_goal_id', $goal)->firstOrFail();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->deleteJson("/api/v1/transactions/{$transaction->transaction_id}")->assertConflict();
    }

    public function test_failed_completion_rolls_back_and_cancel_releases_without_transactions(): void
    {
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '100.00');
        $category = $this->category($user);
        $goal = $this->createGoal($token, ['target_amount' => '100.00']);
        $this->contribute($token, $goal, $account, '100.00');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/completion", ['expenses' => [[
            'account_id' => $account->account_id, 'category_id' => $category->category_id, 'amount' => '101.00',
        ]]])->assertConflict();
        $this->assertDatabaseHas('saving_goals', ['goal_id' => $goal, 'status' => 'IN_PROGRESS']);
        $this->assertSame(0, Transaction::query()->count());
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->deleteJson("/api/v1/saving-goals/{$goal}")->assertNoContent();
        $this->assertDatabaseHas('saving_goals', ['goal_id' => $goal, 'status' => 'CANCELLED']);
        $this->assertSame(0, Transaction::query()->count());
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/saving-goals/{$goal}/summary")->assertOk()
            ->assertJsonPath('data.planning_status', 'CANCELLED')->assertJsonPath('data.budget_allocations', []);
    }

    public function test_required_daily_saving_reallocates_and_budget_intersections_are_exact(): void
    {
        $this->travelToLocal('2026-11-01');
        [$user, $token] = $this->userWithToken();
        Budget::query()->create(['user_id' => $user->user_id, 'name' => 'B1', 'limit_amount' => '5000000', 'start_date' => '2026-10-15', 'end_date' => '2026-11-14', 'alert_threshold' => 80, 'status' => 'ACTIVE']);
        Budget::query()->create(['user_id' => $user->user_id, 'name' => 'B2', 'limit_amount' => '5000000', 'start_date' => '2026-11-15', 'end_date' => '2026-12-14', 'alert_threshold' => 80, 'status' => 'ACTIVE']);
        $account = $this->account($user, '3000000.00');
        $goal = $this->createGoal($token, ['target_amount' => '3000000.00', 'start_date' => '2026-11-01', 'deadline' => '2026-11-30']);
        $this->app['auth']->forgetGuards();
        $summary = $this->withToken($token)->getJson("/api/v1/saving-goals/{$goal}/summary")->assertOk();
        $this->assertSame('100000.00', $summary->json('data.required_daily_saving'));
        $this->assertSame(['1400000.00', '1600000.00'], collect($summary->json('data.budget_allocations'))->pluck('goal_allocation')->all());
        $this->contribute($token, $goal, $account, '1000000.00')->assertCreated();
        $this->travelToLocal('2026-11-02');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/saving-goals/{$goal}/summary")->assertOk()
            ->assertJsonPath('data.remaining_days', 29)->assertJsonPath('data.required_daily_saving', '68965.52');
    }

    public function test_multiple_goals_are_aggregated_for_feasibility_without_blocking_creation(): void
    {
        $this->travelToLocal('2026-11-01');
        [$user, $token] = $this->userWithToken();
        Budget::query()->create(['user_id' => $user->user_id, 'name' => 'B', 'limit_amount' => '1000.00', 'start_date' => '2026-11-01', 'end_date' => '2026-11-30', 'alert_threshold' => 80, 'status' => 'ACTIVE']);
        $this->createGoal($token, ['name' => 'G1', 'target_amount' => '700.00', 'start_date' => '2026-11-01', 'deadline' => '2026-11-30']);
        $second = $this->createGoal($token, ['name' => 'G2', 'target_amount' => '500.00', 'start_date' => '2026-11-01', 'deadline' => '2026-11-30']);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/saving-goals/{$second}/summary")->assertOk()
            ->assertJsonPath('data.planning_status', 'NOT_FEASIBLE')
            ->assertJsonPath('data.budget_allocations.0.total_goal_allocation', '1200.00');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/saving-goals/{$second}/forecast")->assertOk()
            ->assertJsonPath('data.planning_status', 'NOT_FEASIBLE');
    }


    public function test_tc_it_sav_001_future_start_excludes_days_before_start(): void
    {
        $this->travelToLocal('2026-12-01');
        [, $token] = $this->userWithToken();
        $goal = $this->createGoal($token, ['target_amount'=>'2000000.00','start_date'=>'2026-12-11','deadline'=>'2026-12-20']);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/saving-goals/{$goal}/summary")->assertOk()
            ->assertJsonPath('data.remaining_days', 10)->assertJsonPath('data.required_daily_saving', '200000.00');
    }

    public function test_tc_it_sav_002_same_day_goal(): void
    {
        $this->travelToLocal('2026-12-01');
        [, $token] = $this->userWithToken();
        $goal = $this->createGoal($token, ['target_amount'=>'100.00','start_date'=>'2026-12-01','deadline'=>'2026-12-01']);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/saving-goals/{$goal}/summary")->assertOk()
            ->assertJsonPath('data.saved_amount', '0.00')->assertJsonPath('data.remaining_days', 1)
            ->assertJsonPath('data.required_daily_saving', '100.00');
    }

    public function test_tc_it_sav_024_completion_before_target_is_rejected(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1500.00');
        $category = $this->category($user);
        $goal = $this->createGoal($token, ['target_amount'=>'1000.00']);
        $this->contribute($token, $goal, $account, '999.99')->assertCreated();
        $this->app['auth']->forgetGuards();
        $response = $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/completion", ['expenses'=>[
            ['account_id'=>$account->account_id,'category_id'=>$category->category_id,'amount'=>'500.00']
        ]]);
        $this->assertContains($response->status(), [409,422]);
        $this->assertDatabaseHas('saving_goals', ['goal_id'=>$goal,'status'=>'IN_PROGRESS']);
        $this->assertSame(0, Transaction::query()->where('saving_goal_id',$goal)->count());
        $this->assertSame(1, GoalContribution::query()->where('goal_id',$goal)->count());
    }

    public function test_tc_it_sav_039_target_cannot_be_lower_than_saved(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1000.00');
        $goal = $this->createGoal($token, ['target_amount'=>'1000.00']);
        $this->contribute($token, $goal, $account, '600.00')->assertCreated();
        $this->app['auth']->forgetGuards();
        $response = $this->withToken($token)->patchJson("/api/v1/saving-goals/{$goal}", ['target_amount'=>'599.99']);
        $this->assertContains($response->status(), [409,422]);
        $this->assertSame('1000.00', SavingGoal::query()->findOrFail($goal)->target_amount);
        $this->assertSame(1, GoalContribution::query()->where('goal_id',$goal)->count());
    }


    public function test_tc_it_sav_009_available_balance_boundary(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'600.00');
        $goal=$this->createGoal($token,['target_amount'=>'1000.00']);
        $this->contribute($token,$goal,$account,'600.01')->assertConflict();
        $this->assertSame(0,GoalContribution::query()->where('goal_id',$goal)->count());
        $this->assertSame(0,Transaction::query()->where('account_id',$account->account_id)->count());
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/saving-goals/reservations')->assertOk()
            ->assertJsonPath('data.accounts.0.current_balance','600.00')
            ->assertJsonPath('data.accounts.0.reserved_balance','0.00')
            ->assertJsonPath('data.accounts.0.available_balance','600.00');
    }

    public function test_tc_it_sav_017_release_one_cent_over_remaining(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'1000.00');
        $goal=$this->createGoal($token);
        $source=$this->contribute($token,$goal,$account,'500.00')->assertCreated()->json('data.contribution.contribution_id');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/contributions/{$source}/releases",['amount'=>'200.00'])->assertCreated();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/contributions/{$source}/releases",['amount'=>'300.01'])->assertConflict();
        $this->assertSame(2,GoalContribution::query()->where('goal_id',$goal)->count());
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/saving-goals/{$goal}/summary")->assertOk()->assertJsonPath('data.saved_amount','300.00');
    }

    public function test_tc_it_sav_026_completion_below_reserved_amount_releases_remainder(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'1500.00');
        $category=$this->category($user);
        $goal=$this->createGoal($token);
        $this->contribute($token,$goal,$account,'1000.00')->assertCreated();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/completion",['expenses'=>[
            ['account_id'=>$account->account_id,'category_id'=>$category->category_id,'amount'=>'700.00']
        ]])->assertCreated()->assertJsonPath('data.goal.status','COMPLETED');
        $this->assertSame(1,Transaction::query()->where('saving_goal_id',$goal)->count());
        $this->assertSame('700.00',Transaction::query()->where('saving_goal_id',$goal)->value('amount'));
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/saving-goals/reservations')->assertOk()
            ->assertJsonPath('data.accounts.0.current_balance','800.00')
            ->assertJsonPath('data.accounts.0.reserved_balance','0.00');
    }

    public function test_tc_it_sav_028_multiple_expenses_cannot_exceed_account_reservation(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user,$token]=$this->userWithToken();
        $a=$this->account($user,'1000.00');
        $b=$this->account($user,'1000.00');
        $category=$this->category($user);
        $goal=$this->createGoal($token);
        $this->contribute($token,$goal,$a,'600.00')->assertCreated();
        $this->contribute($token,$goal,$b,'400.00')->assertCreated();
        $this->app['auth']->forgetGuards();
        $response=$this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/completion",['expenses'=>[
            ['account_id'=>$a->account_id,'category_id'=>$category->category_id,'amount'=>'400.00'],
            ['account_id'=>$a->account_id,'category_id'=>$category->category_id,'amount'=>'200.01']
        ]]);
        $this->assertContains($response->status(),[409,422]);
        $this->assertSame(0,Transaction::query()->where('saving_goal_id',$goal)->count());
        $this->assertSame(2,GoalContribution::query()->where('goal_id',$goal)->count());
        $this->assertDatabaseHas('saving_goals',['goal_id'=>$goal,'status'=>'IN_PROGRESS']);
        $this->assertSame('600.00',$this->savReservation($token,$a)['reserved_balance']);
        $this->assertSame('400.00',$this->savReservation($token,$b)['reserved_balance']);
        $this->assertSame('1000.00',$this->savReservation($token,$a)['current_balance']);
        $this->assertSame('1000.00',$this->savReservation($token,$b)['current_balance']);
    }


    public function test_tc_it_sav_020_release_entry_cannot_be_released(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'1000.00');
        $goal=$this->createGoal($token);
        $source=$this->contribute($token,$goal,$account,'500.00')->assertCreated()->json('data.contribution.contribution_id');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/contributions/{$source}/releases",['amount'=>'100.00'])->assertCreated();
        $release=GoalContribution::query()->where('goal_id',$goal)->where('entry_type','RELEASE')->firstOrFail()->contribution_id;
        $this->app['auth']->forgetGuards();
        $response=$this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/contributions/{$release}/releases",['amount'=>'50.00']);
        $this->assertContains($response->status(),[404,409,422]);
        $this->assertSame(2,GoalContribution::query()->where('goal_id',$goal)->count());
        $row=$this->savReservation($token,$account);
        $this->assertSame('1000.00',$row['current_balance']);
        $this->assertSame('400.00',$row['reserved_balance']);
        $this->assertSame('600.00',$row['available_balance']);
    }

    public function test_tc_it_sav_021_release_cannot_cross_goals(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'1000.00');
        $g1=$this->createGoal($token,['name'=>'G1']);
        $g2=$this->createGoal($token,['name'=>'G2']);
        $source=$this->contribute($token,$g1,$account,'500.00')->assertCreated()->json('data.contribution.contribution_id');
        $this->app['auth']->forgetGuards();
        $response=$this->withToken($token)->postJson("/api/v1/saving-goals/{$g2}/contributions/{$source}/releases",['amount'=>'100.00']);
        $this->assertContains($response->status(),[404,409,422]);
        $this->assertSame(1,GoalContribution::query()->where('goal_id',$g1)->count());
        $this->assertSame(0,GoalContribution::query()->where('goal_id',$g2)->count());
        $row=$this->savReservation($token,$account);
        $this->assertSame('1000.00',$row['current_balance']);
        $this->assertSame('500.00',$row['reserved_balance']);
        $this->assertSame('500.00',$row['available_balance']);
    }

    public function test_tc_it_sav_038_target_equal_to_saved_stays_in_progress(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'1000.00');
        $goal=$this->createGoal($token);
        $this->contribute($token,$goal,$account,'600.00')->assertCreated();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/saving-goals/{$goal}",['target_amount'=>'600.00'])->assertOk();
        $this->assertDatabaseHas('saving_goals',['goal_id'=>$goal,'status'=>'IN_PROGRESS','target_amount'=>'600.00']);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/saving-goals/{$goal}/summary")->assertOk()->assertJsonPath('data.remaining_amount','0.00');
    }

    public function test_tc_it_sav_062_reservations_aggregate_across_goals(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'1000.00');
        $g1=$this->createGoal($token,['name'=>'G1']);
        $g2=$this->createGoal($token,['name'=>'G2']);
        $this->contribute($token,$g1,$account,'200.00')->assertCreated();
        $this->contribute($token,$g2,$account,'300.00')->assertCreated();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/saving-goals/reservations')->assertOk()
            ->assertJsonPath('data.accounts.0.current_balance','1000.00')
            ->assertJsonPath('data.accounts.0.reserved_balance','500.00')
            ->assertJsonPath('data.accounts.0.available_balance','500.00');
        $this->assertSame(0,Transaction::query()->where('account_id',$account->account_id)->count());
    }

    public function test_tc_it_sav_054_foreign_contribution_history_is_private(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user,$token]=$this->userWithToken();
        [, $otherToken]=$this->userWithToken();
        $account=$this->account($user,'1000.00');
        $goal=$this->createGoal($token);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/contributions",['account_id'=>$account->account_id,'amount'=>'500.00','note'=>'Private contribution fixture'])->assertCreated();
        $this->app['auth']->forgetGuards();
        $response=$this->withToken($otherToken)->getJson("/api/v1/saving-goals/{$goal}/contributions")->assertNotFound();
        $this->assertStringNotContainsString('Private contribution fixture',$response->getContent());
        $this->assertNull($response->json('data.contributions'));
    }

    public function test_tc_it_sav_059_list_requires_authentication(): void
    {
        $this->getJson('/api/v1/saving-goals')->assertUnauthorized();
    }


    public function test_tc_it_sav_029_completion_replay_with_changed_payload(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'1500.00');
        $category=$this->category($user);
        $goal=$this->createGoal($token);
        $this->contribute($token,$goal,$account,'1000.00')->assertCreated();
        $payload=['expenses'=>[['account_id'=>$account->account_id,'category_id'=>$category->category_id,'amount'=>'700.00']]];
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/completion",$payload)->assertCreated();
        $id=Transaction::query()->where('saving_goal_id',$goal)->sole()->transaction_id;
        $count=GoalContribution::query()->where('goal_id',$goal)->count();
        foreach (['700.00','600.00'] as $amount) {
            $payload['expenses'][0]['amount']=$amount;
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/completion",$payload)->assertOk()->assertJsonPath('data.transactions.0.transaction_id',$id);
            $txn=Transaction::query()->where('saving_goal_id',$goal)->sole();
            $this->assertSame($id,$txn->transaction_id);
            $this->assertSame('700.00',$txn->amount);
            $this->assertSame($count,GoalContribution::query()->where('goal_id',$goal)->count());
        }
    }

    public function test_tc_it_sav_035_cancel_twice_releases_each_account_once(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user,$token]=$this->userWithToken();
        $a=$this->account($user,'1000.00');
        $b=$this->account($user,'1000.00');
        $goal=$this->createGoal($token);
        $this->contribute($token,$goal,$a,'600.00')->assertCreated();
        $this->contribute($token,$goal,$b,'400.00')->assertCreated();
        for ($i=0;$i<2;$i++) {
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->deleteJson("/api/v1/saving-goals/{$goal}")->assertNoContent();
            $this->assertDatabaseHas('saving_goals',['goal_id'=>$goal,'status'=>'CANCELLED']);
            $this->assertSame(4,GoalContribution::query()->where('goal_id',$goal)->count());
        }
        $this->app['auth']->forgetGuards();
        $response=$this->withToken($token)->getJson('/api/v1/saving-goals/reservations')->assertOk();
        $rows=collect($response->json('data.accounts'))->keyBy('account_id');
        foreach ([$a,$b] as $account) {
            $this->assertSame('1000.00',$rows[$account->account_id]['current_balance']);
            $this->assertSame('0.00',$rows[$account->account_id]['reserved_balance']);
        }
        $this->assertSame(0,Transaction::query()->whereIn('account_id',[$a->account_id,$b->account_id])->count());
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/saving-goals/{$goal}/summary")->assertOk()->assertJsonPath('data.required_daily_saving',null);
    }

    public function test_tc_it_sav_044_exact_budget_limit_is_on_track(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user,$token]=$this->userWithToken();
        Budget::query()->create(['user_id'=>$user->user_id,'name'=>'B','limit_amount'=>'1000.00','start_date'=>'2026-12-01','end_date'=>'2026-12-10','alert_threshold'=>80,'status'=>'ACTIVE']);
        $goal=$this->createGoal($token,['start_date'=>'2026-12-01','deadline'=>'2026-12-10','target_amount'=>'1000.00']);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/saving-goals/{$goal}/summary")->assertOk()->assertJsonPath('data.planning_status','ON_TRACK')
            ->assertJsonPath('data.budget_allocations.0.goal_allocation','1000.00');
    }


    public function test_tc_it_sav_005_overdue_goal(): void
    {
        $this->travelToLocal('2026-11-30');
        [, $token]=$this->userWithToken();
        $goal=$this->createGoal($token,['start_date'=>'2026-11-01','deadline'=>'2026-11-30']);
        $this->travelToLocal('2026-12-01');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/saving-goals/{$goal}/summary")->assertOk()
            ->assertJsonPath('data.required_daily_saving',null)->assertJsonPath('data.planning_status','OVERDUE');
    }

    public function test_tc_it_sav_006_overdue_funded_goal_does_not_auto_complete(): void
    {
        $this->travelToLocal('2026-11-30');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'1000.00');
        $goal=$this->createGoal($token,['start_date'=>'2026-11-01','deadline'=>'2026-11-30']);
        $this->travelToLocal('2026-12-01');
        $this->contribute($token,$goal,$account,'1000.00')->assertCreated();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/saving-goals/{$goal}/summary")->assertOk()
            ->assertJsonPath('data.planning_status','TARGET_REACHED');
        $this->assertDatabaseHas('saving_goals',['goal_id'=>$goal,'status'=>'IN_PROGRESS']);
    }

    public function test_tc_it_sav_043_budget_spending_creates_planning_risk(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'1000.00');
        $category=$this->category($user);
        Budget::query()->create(['user_id'=>$user->user_id,'name'=>'B','limit_amount'=>'1000.00','start_date'=>'2026-12-01','end_date'=>'2026-12-10','alert_threshold'=>80,'status'=>'ACTIVE']);
        $goal=$this->createGoal($token,['start_date'=>'2026-12-01','deadline'=>'2026-12-10','target_amount'=>'600.00']);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson('/api/v1/transactions',['account_id'=>$account->account_id,'category_id'=>$category->category_id,'transaction_type'=>'EXPENSE','amount'=>'500.00','transaction_date'=>'2026-12-01 03:00:00'])->assertCreated();
        $this->app['auth']->forgetGuards();
        $response=$this->withToken($token)->getJson("/api/v1/saving-goals/{$goal}/summary")->assertOk();
        fwrite(STDERR, "\nSAV043 diagnostic ".json_encode(['summary'=>$response->json('data'),'transactions'=>Transaction::query()->where('account_id',$account->account_id)->get(['transaction_date','status','amount','transaction_type'])->toArray(),'now'=>CarbonImmutable::now(config('finmate.business_timezone'))->toIso8601String()])."\n");
        $response->assertJsonPath('data.planning_status','AT_RISK');
    }


    public function test_tc_it_sav_031_rollback_after_first_expense(): void
    {
        $this->assertCompletionRollbackAt('expense');
    }

    public function test_tc_it_sav_032_rollback_when_release_fails(): void
    {
        $this->assertCompletionRollbackAt('release');
    }

    private function assertCompletionRollbackAt(string $stage): void
    {
        $this->travelToLocal('2026-12-01');
        [$user,$token]=$this->userWithToken();
        $a=$this->account($user,'1000.00');
        $b=$this->account($user,'1000.00');
        $category=$this->category($user);
        $goal=$this->createGoal($token);
        $this->contribute($token,$goal,$a,$stage==='expense'?'600.00':'1000.00')->assertCreated();
        if ($stage==='expense') $this->contribute($token,$goal,$b,'400.00')->assertCreated();
        $observed=0;
        $dispatcher=\Illuminate\Database\Eloquent\Model::getEventDispatcher();
        \Illuminate\Database\Eloquent\Model::setEventDispatcher(clone $dispatcher);
        try {
            if ($stage==='expense') {
                Transaction::creating(function ($model) use ($goal,&$observed) {
                    if ((string)$model->saving_goal_id !== (string)$goal) return;
                    $observed=Transaction::query()->where('saving_goal_id',$goal)->count();
                    if ($observed===1) throw new \RuntimeException('SAV injected second expense failure');
                });
            } else {
                GoalContribution::creating(function ($model) use ($goal,&$observed) {
                    if ((string)$model->goal_id !== (string)$goal || $model->entry_type!=='RELEASE') return;
                    $observed=Transaction::query()->where('saving_goal_id',$goal)->count();
                    if ($observed>0) throw new \RuntimeException('SAV injected release failure');
                });
            }
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/completion",['expenses'=>$stage==='expense'?[
                ['account_id'=>$a->account_id,'category_id'=>$category->category_id,'amount'=>'400.00'],
                ['account_id'=>$b->account_id,'category_id'=>$category->category_id,'amount'=>'300.00']
            ]:[['account_id'=>$a->account_id,'category_id'=>$category->category_id,'amount'=>'700.00']]])->assertStatus(500);
        } finally {
            \Illuminate\Database\Eloquent\Model::setEventDispatcher($dispatcher);
        }
        $this->assertSame(1,$observed,'Fault must occur after expense persistence');
        $this->assertSame(0,Transaction::query()->where('saving_goal_id',$goal)->count());
        $this->assertSame($stage==='expense'?2:1,GoalContribution::query()->where('goal_id',$goal)->count());
        $this->assertDatabaseHas('saving_goals',['goal_id'=>$goal,'status'=>'IN_PROGRESS']);
        $this->app['auth']->forgetGuards();
        $rows=collect($this->withToken($token)->getJson('/api/v1/saving-goals/reservations')->assertOk()->json('data.accounts'))->keyBy('account_id');
        foreach (($stage==='expense'?[[$a,'600.00'],[$b,'400.00']]:[[$a,'1000.00'],[$b,'0.00']]) as [$account,$reserved]) {
            $this->assertSame('1000.00',$rows[$account->account_id]['current_balance']);
            $this->assertSame($reserved,$rows[$account->account_id]['reserved_balance']);
        }
    }


    public function test_tc_it_sav_033_future_completion_expense(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'1500.00');
        $category=$this->category($user);
        $goal=$this->createGoal($token);
        $this->contribute($token,$goal,$account,'1000.00')->assertCreated();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/completion",['expenses'=>[
            ['account_id'=>$account->account_id,'category_id'=>$category->category_id,'amount'=>'700.00','transaction_date'=>'2026-12-05 10:00:00','note'=>'Future purchase']
        ]])->assertCreated()->assertJsonPath('data.goal.status','COMPLETED');
        $txn=Transaction::query()->where('saving_goal_id',$goal)->sole();
        $this->assertSame('700.00',$txn->amount);
        $this->assertSame('2026-12-05',substr((string)$txn->transaction_date,0,10));
        $this->assertSame('Future purchase',$txn->note);
        foreach (['2026-12-01'=>'1500.00','2026-12-06'=>'800.00'] as $date=>$balance) {
            $this->travelToLocal($date);
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->getJson('/api/v1/saving-goals/reservations')->assertOk()
                ->assertJsonPath('data.accounts.0.current_balance',$balance)
                ->assertJsonPath('data.accounts.0.reserved_balance','0.00');
        }
    }

    public function test_tc_it_sav_055_056_closed_goals_reject_contributions(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'2000.00');
        $category=$this->category($user);
        foreach (['COMPLETED','CANCELLED'] as $status) {
            $goal=$this->createGoal($token,['name'=>$status]);
            $this->contribute($token,$goal,$account,'1000.00')->assertCreated();
            $this->app['auth']->forgetGuards();
            if ($status==='COMPLETED') {
                $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/completion",['expenses'=>[
                    ['account_id'=>$account->account_id,'category_id'=>$category->category_id,'amount'=>'700.00']
                ]])->assertCreated();
            } else {
                $this->withToken($token)->deleteJson("/api/v1/saving-goals/{$goal}")->assertNoContent();
            }
            $count=GoalContribution::query()->where('goal_id',$goal)->count();
            $response=$this->contribute($token,$goal,$account,'1.00');
            $this->assertContains($response->status(),[409,422]);
            $this->assertSame($count,GoalContribution::query()->where('goal_id',$goal)->count());
            $this->assertDatabaseHas('saving_goals',['goal_id'=>$goal,'status'=>$status]);
        }
    }


    public function test_tc_it_sav_040_041_closed_goals_reject_updates(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'2000.00');
        $category=$this->category($user);
        foreach (['COMPLETED','CANCELLED'] as $status) {
            $goal=$this->createGoal($token,['name'=>$status]);
            $this->contribute($token,$goal,$account,'1000.00')->assertCreated();
            $this->app['auth']->forgetGuards();
            if ($status==='COMPLETED') {
                $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/completion",['expenses'=>[
                    ['account_id'=>$account->account_id,'category_id'=>$category->category_id,'amount'=>'700.00']
                ]])->assertCreated();
            } else {
                $this->withToken($token)->deleteJson("/api/v1/saving-goals/{$goal}")->assertNoContent();
            }
            $this->app['auth']->forgetGuards();
            $response=$this->withToken($token)->patchJson("/api/v1/saving-goals/{$goal}",['target_amount'=>'1200.00']);
            $this->assertContains($response->status(),[409,422],$status);
            $this->assertDatabaseHas('saving_goals',['goal_id'=>$goal,'status'=>$status,'target_amount'=>'1000.00']);
        }
    }

    public function test_tc_it_sav_036_completed_goal_cannot_be_cancelled(): void
    {
        $this->travelToLocal('2026-12-01');
        [$user,$token]=$this->userWithToken();
        $account=$this->account($user,'1500.00');
        $category=$this->category($user);
        $goal=$this->createGoal($token);
        $this->contribute($token,$goal,$account,'1000.00')->assertCreated();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/completion",['expenses'=>[
            ['account_id'=>$account->account_id,'category_id'=>$category->category_id,'amount'=>'700.00']
        ]])->assertCreated();
        $count=GoalContribution::query()->where('goal_id',$goal)->count();
        $this->app['auth']->forgetGuards();
        $response=$this->withToken($token)->deleteJson("/api/v1/saving-goals/{$goal}");
        $this->assertContains($response->status(),[409,422]);
        $this->assertDatabaseHas('saving_goals',['goal_id'=>$goal,'status'=>'COMPLETED']);
        $this->assertSame($count,GoalContribution::query()->where('goal_id',$goal)->count());
        $this->assertSame(1,Transaction::query()->where('saving_goal_id',$goal)->count());
    }

    public function test_tc_it_sav_003_rounding_after_release(): void
    {
        $this->travelToLocal('2026-12-01');
        [$u,$t]=$this->userWithToken();
        $a=$this->account($u,'1000.00');
        $g=$this->createGoal($t,['target_amount'=>'300.00','start_date'=>'2026-12-01','deadline'=>'2026-12-03']);
        $id=$this->contribute($t,$g,$a,'250.00')->assertCreated()->json('data.contribution.contribution_id');
        $this->app['auth']->forgetGuards();
        $this->withToken($t)->postJson("/api/v1/saving-goals/$g/contributions/$id/releases",['amount'=>'50.00'])->assertCreated();
        $this->app['auth']->forgetGuards();
        $this->withToken($t)->getJson("/api/v1/saving-goals/$g/summary")->assertOk()->assertJsonPath('data.saved_amount','200.00')->assertJsonPath('data.remaining_amount','100.00')->assertJsonPath('data.progress_percentage','66.66')->assertJsonPath('data.required_daily_saving','33.34');
    }

    public function test_tc_it_sav_004_omitted_deadline(): void
    {
        [, $t]=$this->userWithToken();
        $payload=$this->goalPayload();unset($payload['deadline'],$payload['description']);
        $g=$this->withToken($t)->postJson('/api/v1/saving-goals',$payload)->assertCreated()->json('data.goal.goal_id');
        $this->app['auth']->forgetGuards();
        $this->withToken($t)->getJson("/api/v1/saving-goals/$g/summary")->assertOk()->assertJsonPath('data.required_daily_saving',null)->assertJsonPath('data.remaining_days',null);
    }

    public function test_tc_it_sav_010_011_012_rejection_preserves_data(): void
    {
        [$u,$t]=$this->userWithToken();
        [$v]=$this->userWithToken();
        $a=$this->account($u,'2000.00');
        $b=$this->account($v,'2000.00');
        $g=$this->createGoal($t,['target_amount'=>'500.00']);
        $this->contribute($t,$g,$a,'500.01')->assertConflict();
        $this->assertSame(0,GoalContribution::query()->where('goal_id',$g)->count());
        $this->contribute($t,$g,$b,'10.00')->assertUnprocessable();
        $this->assertSame(0,GoalContribution::query()->where('goal_id',$g)->count());
        $row=$this->savReservation($t,$a);
        $this->assertSame('2000.00',$row['current_balance']);
        $this->assertSame('0.00',$row['reserved_balance']);
        $a->update(['status'=>'INACTIVE']);
        $this->contribute($t,$g,$a,'10.00')->assertUnprocessable();
        $this->assertSame(0,GoalContribution::query()->where('goal_id',$g)->count());
        $this->assertSame('2000.00',$a->fresh()->initial_balance);
        $this->assertSame('2000.00',$b->fresh()->initial_balance);
        $this->app['auth']->forgetGuards();
        $this->withToken($t)->getJson("/api/v1/saving-goals/$g/summary")->assertOk()->assertJsonPath('data.saved_amount','0.00')->assertJsonPath('data.remaining_amount','500.00');
        $this->assertSame(0,Transaction::query()->whereIn('account_id',[$a->account_id,$b->account_id])->count());
    }

    public function test_tc_it_sav_037_increase_target(): void
    {
        [$u,$t]=$this->userWithToken();
        $a=$this->account($u,'1000.00');
        $g=$this->createGoal($t);
        $this->contribute($t,$g,$a,'600.00')->assertCreated();
        $this->app['auth']->forgetGuards();
        $this->withToken($t)->patchJson("/api/v1/saving-goals/$g",['target_amount'=>'1200.00','name'=>'Updated goal'])->assertOk()->assertJsonPath('data.goal.name','Updated goal');
        $this->app['auth']->forgetGuards();
        $this->withToken($t)->getJson("/api/v1/saving-goals/$g/summary")->assertOk()->assertJsonPath('data.saved_amount','600.00')->assertJsonPath('data.progress_percentage','50.00')->assertJsonPath('data.remaining_amount','600.00');
        $this->assertDatabaseHas('saving_goals',['goal_id'=>$g,'target_amount'=>'1200.00','name'=>'Updated goal']);
    }

    public function test_tc_it_sav_042_048_budget_risk_does_not_block_create_or_update(): void
    {
        $this->travelToLocal('2026-12-01');
        [$u,$t]=$this->userWithToken();
        Budget::query()->create(['user_id'=>$u->user_id,'name'=>'B','limit_amount'=>'1000.00','start_date'=>'2026-12-01','end_date'=>'2026-12-10','alert_threshold'=>80,'status'=>'ACTIVE']);
        $g=$this->createGoal($t,['target_amount'=>'1200.00','start_date'=>'2026-12-01','deadline'=>'2026-12-10']);
        $this->app['auth']->forgetGuards();
        $this->withToken($t)->getJson("/api/v1/saving-goals/$g/summary")->assertOk()->assertJsonPath('data.planning_status','NOT_FEASIBLE');
        $this->app['auth']->forgetGuards();
        $this->withToken($t)->patchJson("/api/v1/saving-goals/$g",['target_amount'=>'600.00'])->assertOk();
        $this->app['auth']->forgetGuards();
        $this->withToken($t)->getJson("/api/v1/saving-goals/$g/summary")->assertOk()->assertJsonPath('data.planning_status','ON_TRACK');
        $this->app['auth']->forgetGuards();
        $this->withToken($t)->patchJson("/api/v1/saving-goals/$g",['target_amount'=>'1200.00'])->assertOk();
        $this->app['auth']->forgetGuards();
        $this->withToken($t)->getJson("/api/v1/saving-goals/$g/summary")->assertOk()->assertJsonPath('data.planning_status','NOT_FEASIBLE');
    }

    public function test_tc_it_sav_060_061_invalid_and_revoked_token(): void
    {
        [$u,$t]=$this->userWithToken();
        $g=$this->createGoal($t);
        $this->app['auth']->forgetGuards();
        $this->withToken('invalid-token')->getJson("/api/v1/saving-goals/$g/summary")->assertUnauthorized();
        $u->tokens()->delete();
        $this->app['auth']->forgetGuards();
        $this->withToken($t)->getJson("/api/v1/saving-goals/$g/summary")->assertUnauthorized();
    }

    private function savReservation(string $token, Account $account): array
    {
        $this->app['auth']->forgetGuards();
        return collect($this->withToken($token)->getJson('/api/v1/saving-goals/reservations')->assertOk()->json('data.accounts'))->keyBy('account_id')[$account->account_id];
    }

    public function test_tc_it_sav_007_008_reservation_boundaries(): void
    {
        $this->travelToLocal('2026-12-01');
        [$u,$t]=$this->userWithToken();
        $a=$this->account($u,'1000.00');
        $g=$this->createGoal($t,['target_amount'=>'2000.00']);
        $this->assertSame('1000.00',$this->savReservation($t,$a)['available_balance']);
        $id=$this->contribute($t,$g,$a,'400.00')->assertCreated()->json('data.contribution.contribution_id');
        $entry=GoalContribution::query()->findOrFail($id);
        $this->assertSame('2026-12-01',$entry->contribution_date->toDateString());
        $this->assertNull($entry->note);
        $row=$this->savReservation($t,$a);
        $this->assertSame('1000.00',$row['current_balance']);
        $this->assertSame('400.00',$row['reserved_balance']);
        $this->assertSame('600.00',$row['available_balance']);
        $this->contribute($t,$g,$a,'600.00')->assertCreated();
        $this->assertSame('0.00',$this->savReservation($t,$a)['available_balance']);
        $this->assertSame(0,Transaction::query()->where('account_id',$a->account_id)->count());
    }

    public function test_tc_it_sav_015_expense_shortfall_exact(): void
    {
        $this->travelToLocal('2026-12-01');
        [$u,$t]=$this->userWithToken();
        $a=$this->account($u,'1000.00');
        $c=$this->category($u);
        $g=$this->createGoal($t);
        $this->contribute($t,$g,$a,'800.00')->assertCreated();
        $this->app['auth']->forgetGuards();
        $this->withToken($t)->postJson('/api/v1/transactions',['account_id'=>$a->account_id,'category_id'=>$c->category_id,'transaction_type'=>'EXPENSE','amount'=>'500.00','transaction_date'=>'2026-12-01 03:00:00'])->assertCreated()->assertJsonPath('data.reservation_warnings.0.reservation_shortfall','300.00');
        $row=$this->savReservation($t,$a);
        $this->assertSame('500.00',$row['current_balance']);
        $this->assertSame('800.00',$row['reserved_balance']);
        $this->assertSame('-300.00',$row['available_balance']);
        $this->assertSame('800.00',GoalContribution::query()->where('goal_id',$g)->value('amount'));
    }

    public function test_tc_it_sav_025_027_completion_balances(): void
    {
        foreach ([false,true] as $multi) {
            [$u,$t]=$this->userWithToken();
            $a=$this->account($u,$multi?'1000.00':'1500.00');
            $c=$this->category($u);
            $g=$this->createGoal($t);
            $this->contribute($t,$g,$a,$multi?'600.00':'1000.00')->assertCreated();
            $expenses=[['account_id'=>$a->account_id,'category_id'=>$c->category_id,'amount'=>$multi?'500.00':'1000.00']];
            if ($multi) {
                $b=$this->account($u,'1000.00');
                $this->contribute($t,$g,$b,'400.00')->assertCreated();
                $expenses[]=['account_id'=>$b->account_id,'category_id'=>$c->category_id,'amount'=>'300.00'];
            }
            $this->app['auth']->forgetGuards();
            $this->withToken($t)->postJson("/api/v1/saving-goals/$g/completion",['expenses'=>$expenses])->assertCreated()->assertJsonPath('data.goal.status','COMPLETED');
            $row=$this->savReservation($t,$a);
            $this->assertSame('500.00',$row['current_balance']);
            $this->assertSame('0.00',$row['reserved_balance']);
            if ($multi) {
                $row=$this->savReservation($t,$b);
                $this->assertSame('700.00',$row['current_balance']);
                $this->assertSame('0.00',$row['reserved_balance']);
            }
            $this->assertSame($multi?2:1,Transaction::query()->where('saving_goal_id',$g)->count());
            $this->app['auth']->forgetGuards();
            $this->withToken($t)->getJson("/api/v1/saving-goals/$g/summary")->assertOk()->assertJsonPath('data.saved_amount','0.00')->assertJsonPath('data.remaining_amount','0.00')->assertJsonPath('data.progress_percentage','100.00')->assertJsonPath('data.required_daily_saving',null);
        }
    }

    public function test_tc_it_sav_068_069_target_valid_boundaries(): void
    {
        [$u,$t]=$this->userWithToken();
        $a=$this->account($u,'1000.00');
        foreach (['0.01','9999999999999.99'] as $amount) {
            $g=$this->createGoal($t,['target_amount'=>$amount]);
            $this->assertSame($amount,SavingGoal::query()->findOrFail($g)->target_amount);
            $this->assertSame('1000.00',$this->savReservation($t,$a)['current_balance']);
            $this->assertSame('0.00',$this->savReservation($t,$a)['reserved_balance']);
            $this->assertSame(0,Transaction::query()->where('account_id',$a->account_id)->count());
            $this->assertSame(0,GoalContribution::query()->where('account_id',$a->account_id)->count());
        }
    }

    public function test_tc_it_sav_070_071_072_073_invalid_target_boundaries(): void
    {
        [$u,$t]=$this->userWithToken();
        $a=$this->account($u,'1000.00');
        foreach (['0','-1','0.001','10000000000000'] as $amount) {
            $this->app['auth']->forgetGuards();
            $this->withToken($t)->postJson('/api/v1/saving-goals',$this->goalPayload(['target_amount'=>$amount]))->assertUnprocessable()->assertJsonValidationErrors('target_amount');
            $this->assertSame(0,SavingGoal::query()->where('user_id',$u->user_id)->count());
            $this->assertSame('1000.00',$this->savReservation($t,$a)['current_balance']);
            $this->assertSame('0.00',$this->savReservation($t,$a)['reserved_balance']);
            $this->assertSame(0,Transaction::query()->where('account_id',$a->account_id)->count());
            $this->assertSame(0,GoalContribution::query()->where('account_id',$a->account_id)->count());
        }
    }

    public function test_tc_it_sav_016_release_preserves_balance_and_history(): void
    {
        $this->travelToLocal('2026-12-01');
        [$u,$t]=$this->userWithToken();
        $a=$this->account($u,'1000.00');
        $g=$this->createGoal($t);
        $id=$this->contribute($t,$g,$a,'500.00')->assertCreated()->json('data.contribution.contribution_id');
        foreach (['200.00'=>'700.00','300.00'=>'1000.00'] as $amount=>$available) {
            $this->app['auth']->forgetGuards();
            $this->withToken($t)->postJson("/api/v1/saving-goals/$g/contributions/$id/releases",['amount'=>$amount])->assertCreated();
            $row=$this->savReservation($t,$a);
            $this->assertSame('1000.00',$row['current_balance']);
            $this->assertSame($available,$row['available_balance']);
        }
        $this->assertSame('500.00',GoalContribution::query()->findOrFail($id)->amount);
        $releases=GoalContribution::query()->where('goal_id',$g)->where('entry_type','RELEASE')->orderBy('contribution_id')->get();
        $this->assertCount(2,$releases);
        $this->assertSame(['200.00','300.00'],$releases->pluck('amount')->all());
        foreach ($releases as $release) {
            $this->assertEquals($id,$release->source_contribution_id);
            $this->assertEquals($a->account_id,$release->account_id);
            $this->assertSame('2026-12-01',$release->contribution_date->toDateString());
        }
        $this->assertSame(0,Transaction::query()->where('account_id',$a->account_id)->count());
    }

    public function test_tc_it_sav_034_058_cancelled_goal_rejects_mutations(): void
    {
        [$u,$t]=$this->userWithToken();
        $a=$this->account($u,'1000.00');
        $c=$this->category($u);
        $g=$this->createGoal($t);
        $id=$this->contribute($t,$g,$a,'1000.00')->assertCreated()->json('data.contribution.contribution_id');
        $this->app['auth']->forgetGuards();
        $this->withToken($t)->deleteJson("/api/v1/saving-goals/$g")->assertNoContent();
        $count=GoalContribution::query()->where('goal_id',$g)->count();
        $this->app['auth']->forgetGuards();
        $this->withToken($t)->postJson("/api/v1/saving-goals/$g/completion",['expenses'=>[['account_id'=>$a->account_id,'category_id'=>$c->category_id,'amount'=>'100.00']]])->assertConflict();
        $this->app['auth']->forgetGuards();
        $this->withToken($t)->postJson("/api/v1/saving-goals/$g/contributions/$id/releases",['amount'=>'100.00'])->assertConflict();
        $this->assertSame($count,GoalContribution::query()->where('goal_id',$g)->count());
        $this->assertSame(0,Transaction::query()->where('saving_goal_id',$g)->count());
        $this->assertDatabaseHas('saving_goals',['goal_id'=>$g,'status'=>'CANCELLED']);
    }

    public function test_tc_it_sav_057_completed_goal_rejects_release(): void
    {
        [$u,$t]=$this->userWithToken();
        $a=$this->account($u,'1000.00');
        $c=$this->category($u);
        $g=$this->createGoal($t);
        $id=$this->contribute($t,$g,$a,'1000.00')->assertCreated()->json('data.contribution.contribution_id');
        $this->app['auth']->forgetGuards();
        $this->withToken($t)->postJson("/api/v1/saving-goals/$g/completion",['expenses'=>[['account_id'=>$a->account_id,'category_id'=>$c->category_id,'amount'=>'100.00']]])->assertCreated();
        $count=GoalContribution::query()->where('goal_id',$g)->count();
        $this->app['auth']->forgetGuards();
        $this->withToken($t)->postJson("/api/v1/saving-goals/$g/contributions/$id/releases",['amount'=>'100.00'])->assertConflict();
        $this->assertSame($count,GoalContribution::query()->where('goal_id',$g)->count());
        $this->assertSame(1,Transaction::query()->where('saving_goal_id',$g)->count());
        $this->assertSame('0.00',$this->savReservation($t,$a)['reserved_balance']);
    }

    public function test_tc_it_sav_053_foreign_detail_does_not_disclose_goal(): void
    {
        [, $owner]=$this->userWithToken();
        [, $other]=$this->userWithToken();
        $g=$this->createGoal($owner,['name'=>'Private SAV fixture']);
        $this->app['auth']->forgetGuards();
        $response=$this->withToken($other)->getJson("/api/v1/saving-goals/$g")->assertNotFound();
        $this->assertStringNotContainsString('Private SAV fixture',$response->getContent());
    }

    public function test_tc_it_sav_063_064_name_boundaries(): void
    {
        [$u,$t]=$this->userWithToken();
        $a=$this->account($u,'1000.00');
        foreach (['A',str_repeat('B',100)] as $name) {
            $g=$this->createGoal($t,['name'=>$name]);
            $this->assertSame($name,SavingGoal::query()->findOrFail($g)->name);
            $this->assertSame('1000.00',$this->savReservation($t,$a)['current_balance']);
            $this->assertSame('0.00',$this->savReservation($t,$a)['reserved_balance']);
            $this->assertSame(0,Transaction::query()->where('account_id',$a->account_id)->count());
            $this->assertSame(0,GoalContribution::query()->where('account_id',$a->account_id)->count());
        }
    }

    public function test_tc_it_sav_065_066_067_invalid_names(): void
    {
        [$u,$t]=$this->userWithToken();
        $a=$this->account($u,'1000.00');
        foreach ([null,'',str_repeat('B',101)] as $name) {
            $payload=$this->goalPayload(['name'=>$name]);
            if ($name===null) unset($payload['name']);
            $this->app['auth']->forgetGuards();
            $this->withToken($t)->postJson('/api/v1/saving-goals',$payload)->assertUnprocessable()->assertJsonValidationErrors('name');
            $this->assertSame(0,SavingGoal::query()->where('user_id',$u->user_id)->count());
            $this->assertSame('1000.00',$this->savReservation($t,$a)['current_balance']);
            $this->assertSame('0.00',$this->savReservation($t,$a)['reserved_balance']);
            $this->assertSame(0,Transaction::query()->where('account_id',$a->account_id)->count());
            $this->assertSame(0,GoalContribution::query()->where('account_id',$a->account_id)->count());
        }
    }

    public function test_tc_it_sav_045_046_worst_budget_status(): void
    {
        $this->travelToLocal('2026-12-01');
        foreach (['NOT_FEASIBLE','AT_RISK'] as $expected) {
            [$u,$t]=$this->userWithToken();
            $a=$this->account($u,'2000.00');
            $c=$this->category($u);
            foreach ([['2026-12-01','2026-12-05','1000.00'],['2026-12-06','2026-12-10',$expected==='NOT_FEASIBLE'?'200.00':'1000.00']] as [$start,$end,$limit]) {
                Budget::query()->create(['user_id'=>$u->user_id,'name'=>$start,'limit_amount'=>$limit,'start_date'=>$start,'end_date'=>$end,'alert_threshold'=>80,'status'=>'ACTIVE']);
            }
            $g=$this->createGoal($t,['target_amount'=>'600.00','start_date'=>'2026-12-01','deadline'=>'2026-12-10']);
            $this->app['auth']->forgetGuards();
            $this->withToken($t)->postJson('/api/v1/transactions',['account_id'=>$a->account_id,'category_id'=>$c->category_id,'transaction_type'=>'EXPENSE','amount'=>'800.00','transaction_date'=>'2026-12-01 03:00:00'])->assertCreated();
            $this->app['auth']->forgetGuards();
            $response=$this->withToken($t)->getJson("/api/v1/saving-goals/$g/summary")->assertOk()->assertJsonPath('data.planning_status',$expected);
            $this->assertSame(['AT_RISK',$expected==='NOT_FEASIBLE'?'NOT_FEASIBLE':'ON_TRACK'],collect($response->json('data.budget_allocations'))->pluck('feasibility')->all());
        }
    }

    public function test_tc_it_sav_096_to_100_invalid_release_amounts(): void
    {
        [$u,$t]=$this->userWithToken();
        $a=$this->account($u,'1000.00');
        $g=$this->createGoal($t);
        $id=$this->contribute($t,$g,$a,'500.00')->assertCreated()->json('data.contribution.contribution_id');
        foreach ([[],['amount'=>'0'],['amount'=>'-1'],['amount'=>'0.001'],['amount'=>'10000000000000']] as $payload) {
            $this->app['auth']->forgetGuards();
            $this->withToken($t)->postJson("/api/v1/saving-goals/$g/contributions/$id/releases",$payload)->assertUnprocessable()->assertJsonValidationErrors('amount');
            $this->assertSame(1,GoalContribution::query()->where('goal_id',$g)->count());
            $this->assertSame('500.00',$this->savReservation($t,$a)['reserved_balance']);
            $this->assertSame(0,Transaction::query()->where('account_id',$a->account_id)->count());
        }
    }

    public function test_tc_it_sav_101_102_empty_completion(): void
    {
        [$u,$t]=$this->userWithToken();
        $a=$this->account($u,'1000.00');
        $g=$this->createGoal($t);
        $this->contribute($t,$g,$a,'1000.00')->assertCreated();
        foreach ([[],['expenses'=>[]]] as $payload) {
            $this->app['auth']->forgetGuards();
            $this->withToken($t)->postJson("/api/v1/saving-goals/$g/completion",$payload)->assertUnprocessable()->assertJsonValidationErrors('expenses');
            $this->assertDatabaseHas('saving_goals',['goal_id'=>$g,'status'=>'IN_PROGRESS']);
            $this->assertSame(1,GoalContribution::query()->where('goal_id',$g)->count());
            $this->assertSame(0,Transaction::query()->where('saving_goal_id',$g)->count());
            $this->assertSame('1000.00',$this->savReservation($t,$a)['reserved_balance']);
        }
    }

    public function test_tc_it_sav_085_086_contribution_boundaries(): void
    {
        foreach (['0.01','9999999999999.99'] as $amount) {
            [$u,$t]=$this->userWithToken();
            $a=$this->account($u,$amount);
            $g=$this->createGoal($t,['target_amount'=>$amount]);
            $this->contribute($t,$g,$a,$amount)->assertCreated()->assertJsonPath('data.goal_summary.saved_amount',$amount);
            $this->assertSame($amount,GoalContribution::query()->where('goal_id',$g)->value('amount'));
            $row=$this->savReservation($t,$a);
            $this->assertSame($amount,$row['current_balance']);
            $this->assertSame($amount,$row['reserved_balance']);
            $this->assertSame('0.00',$row['available_balance']);
        }
    }

    public function test_tc_it_sav_087_to_091_invalid_contribution_amount(): void
    {
        [$u,$t]=$this->userWithToken();
        $a=$this->account($u,'1000.00');
        $g=$this->createGoal($t);
        foreach ([[],['amount'=>'0'],['amount'=>'-1'],['amount'=>'0.001'],['amount'=>'10000000000000']] as $payload) {
            $this->app['auth']->forgetGuards();
            $this->withToken($t)->postJson("/api/v1/saving-goals/$g/contributions",['account_id'=>$a->account_id]+$payload)->assertUnprocessable()->assertJsonValidationErrors('amount');
            $this->assertSame(0,GoalContribution::query()->where('goal_id',$g)->count());
            $row=$this->savReservation($t,$a);
            $this->assertSame('1000.00',$row['current_balance']);
            $this->assertSame('0.00',$row['reserved_balance']);
            $this->assertSame(0,Transaction::query()->where('account_id',$a->account_id)->count());
        }
    }

    public function test_tc_it_sav_105_108_foreign_completion_resources(): void
    {
        [$u,$t]=$this->userWithToken();
        [$v]=$this->userWithToken();
        $a=$this->account($u,'1000.00');
        $b=$this->account($v,'1000.00');
        $c=$this->category($u);
        $d=$this->category($v);
        $g=$this->createGoal($t);
        $this->contribute($t,$g,$a,'1000.00')->assertCreated();
        foreach ([[$b->account_id,$c->category_id],[$a->account_id,$d->category_id]] as [$account,$category]) {
            $this->app['auth']->forgetGuards();
            $response=$this->withToken($t)->postJson("/api/v1/saving-goals/$g/completion",['expenses'=>[['account_id'=>$account,'category_id'=>$category,'amount'=>'100.00']]]);
            $this->assertContains($response->status(),[403,404,409,422]);
            $this->assertDatabaseHas('saving_goals',['goal_id'=>$g,'status'=>'IN_PROGRESS']);
            $this->assertSame(1,GoalContribution::query()->where('goal_id',$g)->count());
            $this->assertSame(0,Transaction::query()->where('saving_goal_id',$g)->count());
            $this->assertSame('1000.00',$this->savReservation($t,$a)['reserved_balance']);
        }
    }

    public function test_tc_it_sav_049_closed_goals_preserve_historical_budget_allocations(): void
    {
        foreach (['CANCELLED','COMPLETED'] as $status) {
            $this->travelToLocal('2026-12-01');
            [$u,$t]=$this->userWithToken();
            $a=$this->account($u,'1500.00');
            $c=$this->category($u);
            $old=Budget::query()->create(['user_id'=>$u->user_id,'name'=>'Past','limit_amount'=>'2000.00','start_date'=>'2026-12-01','end_date'=>'2026-12-05','alert_threshold'=>80,'status'=>'ACTIVE']);
            $future=Budget::query()->create(['user_id'=>$u->user_id,'name'=>'Future','limit_amount'=>'2000.00','start_date'=>'2026-12-06','end_date'=>'2026-12-10','alert_threshold'=>80,'status'=>'ACTIVE']);
            $g=$this->createGoal($t,['target_amount'=>'1000.00','start_date'=>'2026-12-01','deadline'=>'2026-12-10']);
            $service=app(\App\Services\BudgetGoalAllocationSnapshotService::class);
            $this->assertSame('500.00',$service->projection($old)['total_goal_allocation']);
            $this->assertSame('500.00',$service->projection($future)['total_goal_allocation']);
            $this->travelToLocal('2026-12-06');
            $service->refreshUser($u->user_id);
            $history=$service->projection($old);
            $this->assertTrue($history['historical_snapshot']);
            $this->assertSame('500.00',$history['total_goal_allocation']);
            if ($status==='COMPLETED') {
                $this->contribute($t,$g,$a,'1000.00')->assertCreated();
                $this->app['auth']->forgetGuards();
                $this->withToken($t)->postJson("/api/v1/saving-goals/$g/completion",['expenses'=>[['account_id'=>$a->account_id,'category_id'=>$c->category_id,'amount'=>'700.00']]])->assertCreated();
            } else {
                $this->app['auth']->forgetGuards();
                $this->withToken($t)->deleteJson("/api/v1/saving-goals/$g")->assertNoContent();
            }
            $this->assertSame('0.00',$service->projection($future)['total_goal_allocation']);
            $this->assertSame($history,$service->projection($old));
        }
    }

    private function goalPayload(array $overrides = []): array
    {
        return array_merge(['name' => 'Laptop', 'target_amount' => '1000.00', 'start_date' => '2026-01-01', 'deadline' => '2027-01-01'], $overrides);
    }

    private function createGoal(string $token, array $overrides = []): int
    {
        $this->app['auth']->forgetGuards();

        return $this->withToken($token)->postJson('/api/v1/saving-goals', $this->goalPayload($overrides))->assertCreated()->json('data.goal.goal_id');
    }

    private function contribute(string $token, int $goal, Account $account, string $amount)
    {
        $this->app['auth']->forgetGuards();

        return $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/contributions", ['account_id' => $account->account_id, 'amount' => $amount]);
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

    private function category(User $user): Category
    {
        return Category::query()->create(['user_id' => $user->user_id, 'category_name' => fake()->unique()->word(), 'category_type' => 'EXPENSE', 'status' => 'ACTIVE']);
    }

    private function travelToLocal(string $date): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse($date.' 12:00:00', config('finmate.business_timezone')));
    }
}
