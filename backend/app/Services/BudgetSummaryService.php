<?php

namespace App\Services;

use App\Models\Budget;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\DB;

class BudgetSummaryService
{
    public function __construct(private readonly BudgetGoalAllocationSnapshotService $goalAllocations) {}

    /** @return array<string, mixed> */
    public function summarize(Budget $budget): array
    {
        $timezone = config('finmate.business_timezone', 'Asia/Ho_Chi_Minh');
        $from = CarbonImmutable::parse($budget->start_date->toDateString(), $timezone)->startOfDay()->utc();
        $until = CarbonImmutable::parse($budget->end_date->toDateString(), $timezone)->addDay()->startOfDay()->utc();

        $spent = (string) DB::table('transactions as t')
            ->join('accounts as a', 'a.account_id', '=', 't.account_id')
            ->where('a.user_id', $budget->user_id)
            ->where('t.transaction_type', 'EXPENSE')
            ->where('t.status', 'COMPLETED')
            ->where('t.transaction_date', '>=', $from)
            ->where('t.transaction_date', '<', $until)
            ->selectRaw('COALESCE(SUM(t.amount), 0)::numeric(15,2) AS spent_amount')
            ->value('spent_amount');

        $limit = (string) $budget->limit_amount;
        $remaining = bcsub($limit, $spent, 2);
        $usage = bcdiv(bcmul($spent, '100', 4), $limit, 2);
        $warning = bccomp($usage, '100', 2) >= 0
            ? 'EXCEEDED'
            : (bccomp($usage, (string) $budget->alert_threshold, 2) >= 0 ? 'WARNING' : 'NORMAL');
        $allocation = $this->goalAllocations->projection($budget);
        $effective = bcsub($limit, $allocation['total_goal_allocation'], 2);
        $remainingEffective = bcsub($effective, $spent, 2);
        $today = CarbonImmutable::now($timezone)->startOfDay();
        $remainingDays = $today->greaterThan($budget->end_date)
            ? 0
            : (int) $today->max($budget->start_date)->diffInDays($budget->end_date) + 1;
        $capacity = $remainingDays > 0 ? $this->divideMoney($remainingEffective, $remainingDays) : null;
        $warnings = [];
        if (bccomp($allocation['total_goal_allocation'], $limit, 2) > 0) {
            $warnings[] = ['code' => 'GOAL_ALLOCATION_EXCEEDS_BUDGET', 'message' => 'Tổng phân bổ mục tiêu vượt hạn mức Budget.', 'suggestion' => 'Điều chỉnh Goal Allocation, deadline hoặc hạn mức Budget.'];
        }
        if (bccomp($remainingEffective, '0', 2) < 0) {
            $warnings[] = ['code' => 'EFFECTIVE_BUDGET_EXCEEDED', 'message' => 'Chi tiêu và phân bổ mục tiêu đã vượt Effective Budget.', 'suggestion' => 'Xem lại chi tiêu hoặc điều chỉnh kế hoạch Goal; hệ thống không tự giải phóng Contribution.'];
        }
        if ($capacity !== null && bccomp($capacity, '0', 2) < 0) {
            $warnings[] = ['code' => 'NEGATIVE_DAILY_SPENDING_CAPACITY', 'message' => 'Daily Spending Capacity đang âm.', 'suggestion' => 'Điều chỉnh kế hoạch chi tiêu hoặc Saving Goals.'];
        }

        return [
            'limit_amount' => $limit,
            'spent_amount' => $spent,
            'remaining_amount' => $remaining,
            'usage_percentage' => $usage,
            'warning_status' => $warning,
            'total_goal_allocation' => $allocation['total_goal_allocation'],
            'effective_budget' => $effective,
            'remaining_effective_budget' => $remainingEffective,
            'remaining_budget_days' => $remainingDays,
            'daily_spending_capacity' => $capacity,
            'goal_allocations' => $allocation['goals'],
            'goal_allocation_historical_snapshot' => $allocation['historical_snapshot'],
            'planning_warnings' => $warnings,
        ];
    }

    private function divideMoney(string $amount, int $divisor): string
    {
        $cents = (int) bcmul($amount, '100', 0);
        $sign = $cents < 0 ? -1 : 1;
        $absolute = abs($cents);
        $quotient = intdiv($absolute, $divisor);
        if (($absolute % $divisor) * 2 >= $divisor) {
            $quotient++;
        }

        return bcdiv((string) ($quotient * $sign), '100', 2);
    }
}
