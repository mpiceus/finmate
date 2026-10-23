<?php

namespace App\Services;

use App\Models\Budget;
use App\Models\BudgetGoalAllocationSnapshot;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\DB;

class BudgetGoalAllocationSnapshotService
{
    public function __construct(
        private readonly GoalAllocationService $allocations,
        private readonly FinancialLockService $locks,
    ) {}

    /** @return array{total_goal_allocation:string, goals:array, historical_snapshot:bool} */
    public function projection(Budget $budget): array
    {
        $today = $this->today();
        $snapshot = BudgetGoalAllocationSnapshot::query()->find($budget->budget_id);
        if ($budget->end_date->lt($today)) {
            if ($snapshot !== null) {
                return ['total_goal_allocation' => (string) $snapshot->total_goal_allocation, 'goals' => $snapshot->goal_allocations, 'historical_snapshot' => true];
            }

            $asOf = CarbonImmutable::parse($budget->end_date->toDateString(), config('finmate.business_timezone'))->startOfDay();

            return [...$this->allocations->forBudget($budget, $asOf), 'historical_snapshot' => false];
        }
        $projection = $this->allocations->forBudget($budget);

        return [...$projection, 'historical_snapshot' => false];
    }

    public function refreshUser(int $userId): void
    {
        DB::transaction(function () use ($userId): void {
            $this->locks->lockUser($userId);
            $today = $this->today();
            $this->finalizeEndedForUser($userId);
            $budgets = Budget::query()->where('user_id', $userId)->whereDate('end_date', '>=', $today)->orderBy('budget_id')->get();
            foreach ($budgets as $budget) {
                $projection = $this->allocations->forBudget($budget, $today);
                BudgetGoalAllocationSnapshot::query()->updateOrCreate(['budget_id' => $budget->budget_id], [
                    'total_goal_allocation' => $projection['total_goal_allocation'],
                    'goal_allocations' => $projection['goals'], 'calculated_at' => now(), 'finalized_at' => null,
                ]);
            }
        });
    }

    public function finalizeEndedForUser(int $userId): void
    {
        $today = $this->today();
        $budgets = Budget::query()->where('user_id', $userId)->whereDate('end_date', '<', $today)->orderBy('budget_id')->get();
        foreach ($budgets as $budget) {
            $snapshot = BudgetGoalAllocationSnapshot::query()->whereKey($budget->budget_id)->lockForUpdate()->first();
            if ($snapshot !== null && $snapshot->finalized_at !== null) {
                continue;
            }
            if ($snapshot === null) {
                $asOf = CarbonImmutable::parse($budget->end_date->toDateString(), config('finmate.business_timezone'))->startOfDay();
                $projection = $this->allocations->forBudget($budget, $asOf);
                $snapshot = BudgetGoalAllocationSnapshot::query()->create([
                    'budget_id' => $budget->budget_id, 'total_goal_allocation' => $projection['total_goal_allocation'],
                    'goal_allocations' => $projection['goals'], 'calculated_at' => now(),
                ]);
            }
            $snapshot->update(['finalized_at' => now()]);
        }
    }

    private function today(): CarbonImmutable
    {
        return CarbonImmutable::now(config('finmate.business_timezone'))->startOfDay();
    }
}
