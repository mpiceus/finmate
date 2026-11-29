<?php

namespace App\Services;

use App\Models\Budget;
use App\Models\SavingGoal;
use Carbon\CarbonImmutable;
use Illuminate\Support\Collection;

class GoalPlanningService
{
    public function __construct(
        private readonly GoalBalanceService $balances,
        private readonly BudgetSummaryService $budgets,
        private readonly GoalAllocationService $allocations,
    ) {}

    /** @return array<string, mixed> */
    public function goalProjection(SavingGoal $goal): array
    {
        $today = CarbonImmutable::now(config('finmate.business_timezone'))->startOfDay();
        $saved = $this->balances->savedAmount($goal);
        $remaining = bccomp((string) $goal->target_amount, $saved, 2) > 0 ? bcsub((string) $goal->target_amount, $saved, 2) : '0.00';
        $targetReached = bccomp($saved, (string) $goal->target_amount, 2) >= 0;
        if ($goal->status !== 'IN_PROGRESS') {
            return [
                'saved_amount' => $saved,
                'remaining_amount' => $goal->status === 'COMPLETED' ? '0.00' : $remaining,
                'progress_percentage' => $goal->status === 'COMPLETED' ? '100.00' : bcdiv(bcmul($saved, '100', 4), (string) $goal->target_amount, 2),
                'target_reached' => $goal->status === 'COMPLETED',
                'remaining_days' => null,
                'required_daily_saving' => null,
                'planning_status' => $goal->status,
                'forecast_basis' => null,
                'budget_allocations' => collect(),
            ];
        }
        $days = null;
        $daily = null;
        $planningStatus = $targetReached ? 'TARGET_REACHED' : 'ON_TRACK';
        if ($goal->deadline !== null) {
            $deadline = CarbonImmutable::parse($goal->deadline->toDateString(), config('finmate.business_timezone'))->startOfDay();
            if ($deadline->lessThan($today)) {
                $days = 0;
                $planningStatus = $targetReached ? 'TARGET_REACHED' : 'OVERDUE';
            } else {
                $days = (int) $today->diffInDays($deadline) + 1;
                $remainingCents = (int) bcmul($remaining, '100', 0);
                $daily = bcdiv((string) intdiv($remainingCents + $days - 1, $days), '100', 2);
            }
        }

        $allocations = $this->budgetAllocations($goal, $remaining, $today);
        if (! $targetReached && $planningStatus !== 'OVERDUE') {
            if ($allocations->contains(fn ($row) => $row['feasibility'] === 'NOT_FEASIBLE')) {
                $planningStatus = 'NOT_FEASIBLE';
            } elseif ($allocations->contains(fn ($row) => $row['feasibility'] === 'AT_RISK')) {
                $planningStatus = 'AT_RISK';
            }
        }

        return [
            'saved_amount' => $saved,
            'remaining_amount' => $remaining,
            'progress_percentage' => bcdiv(bcmul($saved, '100', 4), (string) $goal->target_amount, 2),
            'target_reached' => $targetReached,
            'remaining_days' => $days,
            'required_daily_saving' => $daily,
            'planning_status' => $planningStatus,
            'forecast_basis' => 'Budget và tiến độ hiện tại; không bảo đảm dòng tiền tương lai.',
            'budget_allocations' => $allocations->values(),
        ];
    }

    /** @return Collection<int, array<string, mixed>> */
    private function budgetAllocations(SavingGoal $goal, string $remaining, CarbonImmutable $today)
    {
        if ($goal->deadline === null || bccomp($remaining, '0', 2) <= 0) {
            return collect();
        }
        $start = CarbonImmutable::parse($goal->start_date->toDateString(), config('finmate.business_timezone'))->max($today);
        $deadline = CarbonImmutable::parse($goal->deadline->toDateString(), config('finmate.business_timezone'));
        if ($deadline->lessThan($start)) {
            return collect();
        }

        return Budget::query()->where('user_id', $goal->user_id)->where('status', 'ACTIVE')
            ->whereDate('end_date', '>=', $start)->whereDate('start_date', '<=', $deadline)
            ->orderBy('start_date')->get()->map(function (Budget $budget) use ($goal, $today): array {
                $allocation = $this->allocations->forGoalAndBudget($goal, $budget, $today);
                $summary = $this->budgets->summarize($budget);
                $allGoals = $summary['total_goal_allocation'];
                $effective = $summary['effective_budget'];
                $remainingEffective = $summary['remaining_effective_budget'];
                $remainingDays = $summary['remaining_budget_days'];
                $capacity = $summary['daily_spending_capacity'];

                return [
                    'budget_id' => $budget->budget_id,
                    'goal_allocation' => $allocation,
                    'total_goal_allocation' => $allGoals,
                    'effective_budget' => $effective,
                    'actual_expenses' => $summary['spent_amount'],
                    'remaining_effective_budget' => $remainingEffective,
                    'remaining_budget_days' => $remainingDays,
                    'daily_spending_capacity' => $capacity,
                    'feasibility' => bccomp($allGoals, (string) $budget->limit_amount, 2) > 0 ? 'NOT_FEASIBLE' : (bccomp($remainingEffective, '0', 2) < 0 ? 'AT_RISK' : 'ON_TRACK'),
                ];
            });
    }
}
