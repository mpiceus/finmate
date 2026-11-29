<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\Budget;
use App\Models\BudgetGoalAllocationSnapshot;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\Artisan;
use Tests\TestCase;

class BudgetGoalIntegrationTest extends TestCase
{
    use DatabaseTransactions;

    protected function tearDown(): void
    {
        CarbonImmutable::setTestNow();
        parent::tearDown();
    }

    public function test_budget_summary_includes_exact_cross_period_goal_allocations(): void
    {
        $this->travelToLocal('2026-11-01');
        [$user, $token] = $this->userWithToken();
        $first = $this->budget($user, 'B1', '5000000.00', '2026-10-15', '2026-11-14');
        $second = $this->budget($user, 'B2', '5000000.00', '2026-11-15', '2026-12-14');
        $goal = $this->createGoal($token, ['target_amount' => '3000000.00', 'start_date' => '2026-11-01', 'deadline' => '2026-11-30']);

        $one = $this->summary($token, $first)->assertJsonPath('data.summary.total_goal_allocation', '1400000.00')
            ->assertJsonPath('data.summary.effective_budget', '3600000.00')
            ->assertJsonPath('data.summary.goal_allocations.0.goal_id', $goal);
        $two = $this->summary($token, $second)->assertJsonPath('data.summary.total_goal_allocation', '1600000.00')
            ->assertJsonPath('data.summary.effective_budget', '3400000.00');
        $this->assertSame('1400000.00', $one->json('data.summary.goal_allocations.0.allocation_amount'));
        $this->assertSame('1600000.00', $two->json('data.summary.goal_allocations.0.allocation_amount'));
    }

    public function test_multiple_goals_and_contribution_release_update_budget_projection(): void
    {
        $this->travelToLocal('2026-11-01');
        [$user, $token] = $this->userWithToken();
        $budget = $this->budget($user, 'November', '5000.00', '2026-11-01', '2026-11-30');
        $account = $this->account($user, '5000.00');
        $first = $this->createGoal($token, ['name' => 'G1', 'target_amount' => '3000.00', 'start_date' => '2026-11-01', 'deadline' => '2026-11-30']);
        $this->createGoal($token, ['name' => 'G2', 'target_amount' => '1000.00', 'start_date' => '2026-11-01', 'deadline' => '2026-11-30']);
        $this->summary($token, $budget)->assertJsonPath('data.summary.total_goal_allocation', '4000.00');

        $this->app['auth']->forgetGuards();
        $contribution = $this->withToken($token)->postJson("/api/v1/saving-goals/{$first}/contributions", ['account_id' => $account->account_id, 'amount' => '1000.00'])
            ->assertCreated()->json('data.contribution.contribution_id');
        $this->summary($token, $budget)->assertJsonPath('data.summary.total_goal_allocation', '3000.00');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/saving-goals/{$first}/contributions/{$contribution}/releases", ['amount' => '500.00'])->assertCreated();
        $this->summary($token, $budget)->assertJsonPath('data.summary.total_goal_allocation', '3500.00');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/saving-goals/{$first}", ['target_amount' => '2500.00'])->assertOk();
        $this->summary($token, $budget)->assertJsonPath('data.summary.total_goal_allocation', '3000.00');
    }

    public function test_budget_summary_returns_structured_non_blocking_warnings(): void
    {
        $this->travelToLocal('2026-11-01');
        [$user, $token] = $this->userWithToken();
        $budget = $this->budget($user, 'Small', '1000.00', '2026-11-01', '2026-11-30');
        $this->createGoal($token, ['target_amount' => '1200.00', 'start_date' => '2026-11-01', 'deadline' => '2026-11-30']);
        $response = $this->summary($token, $budget)
            ->assertJsonPath('data.summary.total_goal_allocation', '1200.00')
            ->assertJsonPath('data.summary.remaining_effective_budget', '-200.00')
            ->assertJsonPath('data.summary.daily_spending_capacity', '-6.67');
        $codes = collect($response->json('data.summary.planning_warnings'))->pluck('code');
        $this->assertTrue($codes->contains('GOAL_ALLOCATION_EXCEEDS_BUDGET'));
        $this->assertTrue($codes->contains('EFFECTIVE_BUDGET_EXCEEDED'));
        $this->assertTrue($codes->contains('NEGATIVE_DAILY_SPENDING_CAPACITY'));
    }

    public function test_ended_budget_snapshot_is_not_changed_by_later_contribution(): void
    {
        $this->travelToLocal('2026-11-01');
        [$user, $token] = $this->userWithToken();
        $ended = $this->budget($user, 'Old', '5000000.00', '2026-10-15', '2026-11-14');
        $this->budget($user, 'Current', '5000000.00', '2026-11-15', '2026-12-14');
        $account = $this->account($user, '3000000.00');
        $goal = $this->createGoal($token, ['target_amount' => '3000000.00', 'start_date' => '2026-11-01', 'deadline' => '2026-11-30']);
        $this->summary($token, $ended)->assertJsonPath('data.summary.total_goal_allocation', '1400000.00');

        $this->travelToLocal('2026-11-15');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/contributions", ['account_id' => $account->account_id, 'amount' => '2000000.00'])->assertCreated();
        $this->summary($token, $ended)
            ->assertJsonPath('data.summary.total_goal_allocation', '1400000.00')
            ->assertJsonPath('data.summary.goal_allocation_historical_snapshot', true)
            ->assertJsonPath('data.summary.remaining_budget_days', 0)
            ->assertJsonPath('data.summary.daily_spending_capacity', null);
    }

    public function test_goal_without_deadline_and_overdue_goal_have_no_allocation(): void
    {
        $this->travelToLocal('2026-11-10');
        [$user, $token] = $this->userWithToken();
        $budget = $this->budget($user, 'Current', '1000.00', '2026-11-01', '2026-11-30');
        $this->createGoal($token, ['name' => 'No deadline', 'deadline' => null]);
        $this->createGoal($token, ['name' => 'Overdue', 'start_date' => '2026-01-01', 'deadline' => '2026-11-09']);
        $this->summary($token, $budget)->assertJsonPath('data.summary.total_goal_allocation', '0.00')
            ->assertJsonPath('data.summary.goal_allocations', []);
    }

    public function test_budget_goal_snapshot_command_is_executable_and_idempotent(): void
    {
        $this->travelToLocal('2026-11-01');
        [$user, $token] = $this->userWithToken();
        $budget = $this->budget($user, 'November', '5000.00', '2026-11-01', '2026-11-30');
        $this->createGoal($token, ['target_amount' => '3000.00']);

        $this->assertSame(0, Artisan::call('finmate:snapshot-budget-goals'));
        $first = BudgetGoalAllocationSnapshot::query()->findOrFail($budget->budget_id);
        $this->assertSame('3000.00', (string) $first->total_goal_allocation);
        $this->assertSame(0, Artisan::call('finmate:snapshot-budget-goals'));
        $this->assertDatabaseCount('budget_goal_allocation_snapshots', 1);
        $this->assertSame('3000.00', (string) BudgetGoalAllocationSnapshot::query()->findOrFail($budget->budget_id)->total_goal_allocation);
    }

    private function summary(string $token, Budget $budget)
    {
        $this->app['auth']->forgetGuards();

        return $this->withToken($token)->getJson("/api/v1/budgets/{$budget->budget_id}/summary")->assertOk();
    }

    private function createGoal(string $token, array $overrides): int
    {
        $this->app['auth']->forgetGuards();

        return $this->withToken($token)->postJson('/api/v1/saving-goals', array_merge([
            'name' => 'Goal', 'target_amount' => '1000.00', 'start_date' => '2026-11-01', 'deadline' => '2026-11-30',
        ], $overrides))->assertCreated()->json('data.goal.goal_id');
    }

    private function budget(User $user, string $name, string $limit, string $start, string $end): Budget
    {
        return Budget::query()->create(['user_id' => $user->user_id, 'name' => $name, 'limit_amount' => $limit, 'start_date' => $start, 'end_date' => $end, 'alert_threshold' => 80, 'status' => 'ACTIVE']);
    }

    private function account(User $user, string $balance): Account
    {
        return Account::query()->create(['user_id' => $user->user_id, 'account_name' => fake()->unique()->word(), 'account_type' => 'REGULAR', 'bank_name' => 'Bank', 'bank_account_number' => fake()->unique()->numerify('########'), 'initial_balance' => $balance, 'status' => 'ACTIVE']);
    }

    private function userWithToken(): array
    {
        $user = User::factory()->create();

        return [$user, $user->createToken('test')->plainTextToken];
    }

    private function travelToLocal(string $date): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse($date.' 12:00:00', config('finmate.business_timezone')));
    }
}
