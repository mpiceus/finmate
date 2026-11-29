<?php

namespace App\Services;

use App\Models\Budget;
use App\Models\SavingGoal;
use Carbon\CarbonImmutable;

class GoalAllocationService
{
    public function __construct(private readonly GoalBalanceService $balances) {}

    /** @return array{total_goal_allocation:string, goals:array<int, array<string, int|string>>} */
    public function forBudget(Budget $budget, ?CarbonImmutable $asOf = null): array
    {
        $asOf ??= CarbonImmutable::now(config('finmate.business_timezone'))->startOfDay();
        $goals = SavingGoal::query()->where('user_id', $budget->user_id)->where('status', 'IN_PROGRESS')->orderBy('goal_id')->get();
        $details = [];
        $total = '0.00';
        foreach ($goals as $goal) {
            $amount = $this->forGoalAndBudget($goal, $budget, $asOf);
            if (bccomp($amount, '0', 2) <= 0) {
                continue;
            }
            $details[] = ['goal_id' => $goal->goal_id, 'name' => $goal->name, 'allocation_amount' => $amount];
            $total = bcadd($total, $amount, 2);
        }

        return ['total_goal_allocation' => $total, 'goals' => $details];
    }

    public function forGoalAndBudget(SavingGoal $goal, Budget $budget, CarbonImmutable $asOf): string
    {
        if ($goal->status !== 'IN_PROGRESS' || $goal->deadline === null) {
            return '0.00';
        }
        $timezone = config('finmate.business_timezone');
        $start = CarbonImmutable::parse($goal->start_date->toDateString(), $timezone)->startOfDay()->max($asOf);
        $deadline = CarbonImmutable::parse($goal->deadline->toDateString(), $timezone)->startOfDay();
        $from = CarbonImmutable::parse($budget->start_date->toDateString(), $timezone)->startOfDay()->max($start);
        $to = CarbonImmutable::parse($budget->end_date->toDateString(), $timezone)->startOfDay()->min($deadline);
        if ($deadline->lessThan($start) || $to->lessThan($from)) {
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
