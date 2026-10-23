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
        $days = (int) $start->diffInDays($deadline) + 1;
        $cents = (int) bcmul($remaining, '100', 0);
        $base = intdiv($cents, $days);
        $remainder = $cents % $days;

        return Budget::query()->where('user_id', $goal->user_id)->where('status', 'ACTIVE')
            ->whereDate('end_date', '>=', $start)->whereDate('start_date', '<=', $deadline)
            ->orderBy('start_date')->get()->map(function (Budget $budget) use ($goal, $start, $deadline, $base, $remainder): array {
                $from = CarbonImmutable::parse($budget->start_date->toDateString(), config('finmate.business_timezone'))->startOfDay()->max($start);
                $to = CarbonImmutable::parse($budget->end_date->toDateString(), config('finmate.business_timezone'))->startOfDay()->min($deadline);
                $allocationCents = 0;
                for ($day = $from; $day->lessThanOrEqualTo($to); $day = $day->addDay()) {
                    $index = (int) $start->diffInDays($day);
                    $allocationCents += $base + ($index < $remainder ? 1 : 0);
                }
                $allocation = bcdiv((string) $allocationCents, '100', 2);
                $allGoals = $this->totalGoalAllocationForBudget($budget, $goal, $allocation);
                $summary = $this->budgets->summarize($budget);
                $effective = bcsub((string) $budget->limit_amount, $allGoals, 2);
                $remainingEffective = bcsub($effective, $summary['spent_amount'], 2);
                $today = CarbonImmutable::now(config('finmate.business_timezone'))->startOfDay();
                $remainingDays = $today->greaterThan($budget->end_date) ? 0 : (int) $today->max($budget->start_date)->diffInDays($budget->end_date) + 1;
                $capacity = $remainingDays > 0 ? bcdiv($remainingEffective, (string) $remainingDays, 2) : null;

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

    private function totalGoalAllocationForBudget(Budget $budget, SavingGoal $current, string $currentAllocation): string
    {
        $total = $currentAllocation;
        $others = SavingGoal::query()->where('user_id', $current->user_id)->where('status', 'IN_PROGRESS')->whereKeyNot($current->goal_id)->get();
        foreach ($others as $goal) {
            $projection = $this->goalProjectionWithoutFeasibility($goal, $budget);
            $total = bcadd($total, $projection, 2);
        }

        return $total;
    }

    private function goalProjectionWithoutFeasibility(SavingGoal $goal, Budget $budget): string
    {
        if ($goal->deadline === null) {
            return '0.00';
        }
        $today = CarbonImmutable::now(config('finmate.business_timezone'))->startOfDay();
        $start = CarbonImmutable::parse($goal->start_date->toDateString(), config('finmate.business_timezone'))->startOfDay()->max($today);
        $deadline = CarbonImmutable::parse($goal->deadline->toDateString(), config('finmate.business_timezone'))->startOfDay();
        $from = CarbonImmutable::parse($budget->start_date->toDateString(), config('finmate.business_timezone'))->startOfDay()->max($start);
        $to = CarbonImmutable::parse($budget->end_date->toDateString(), config('finmate.business_timezone'))->startOfDay()->min($deadline);
        if ($to->lessThan($from) || $deadline->lessThan($start)) {
            return '0.00';
        }
        $remaining = bcsub((string) $goal->target_amount, $this->balances->savedAmount($goal), 2);
        if (bccomp($remaining, '0', 2) <= 0) {
            return '0.00';
        }
        $allDays = (int) $start->diffInDays($deadline) + 1;
        $cents = (int) bcmul($remaining, '100', 0);
        $base = intdiv($cents, $allDays);
        $remainder = $cents % $allDays;
        $sum = 0;
        for ($day = $from; $day->lessThanOrEqualTo($to); $day = $day->addDay()) {
            $sum += $base + ((int) $start->diffInDays($day) < $remainder ? 1 : 0);
        }

        return bcdiv((string) $sum, '100', 2);
    }
}
