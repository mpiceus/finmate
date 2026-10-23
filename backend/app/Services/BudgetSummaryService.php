<?php

namespace App\Services;

use App\Models\Budget;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\DB;

class BudgetSummaryService
{
    /** @return array<string, string> */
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

        return [
            'limit_amount' => $limit,
            'spent_amount' => $spent,
            'remaining_amount' => $remaining,
            'usage_percentage' => $usage,
            'warning_status' => $warning,
        ];
    }
}
