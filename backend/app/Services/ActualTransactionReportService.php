<?php

namespace App\Services;

use Carbon\CarbonImmutable;
use Illuminate\Database\Query\Builder;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

class ActualTransactionReportService
{
    /** @return array{from:CarbonImmutable,to:CarbonImmutable,actual_to:CarbonImmutable,timezone:string} */
    public function period(array $filters): array
    {
        $timezone = config('finmate.business_timezone', 'Asia/Ho_Chi_Minh');
        $now = CarbonImmutable::now($timezone);
        $from = isset($filters['date_from'])
            ? CarbonImmutable::parse($filters['date_from'], $timezone)->startOfDay()
            : $now->startOfMonth()->startOfDay();
        $to = isset($filters['date_to'])
            ? CarbonImmutable::parse($filters['date_to'], $timezone)->endOfDay()
            : $now->endOfDay();

        return ['from' => $from, 'to' => $to, 'actual_to' => $to->min($now), 'timezone' => $timezone];
    }

    public function query(int $userId, CarbonImmutable $from, CarbonImmutable $actualTo): Builder
    {
        return DB::table('transactions as t')
            ->join('accounts as a', 'a.account_id', '=', 't.account_id')
            ->where('a.user_id', $userId)
            ->where('t.status', 'COMPLETED')
            ->where('t.transaction_date', '>=', $from->utc())
            ->where('t.transaction_date', '<=', $actualTo->utc());
    }

    /** @return array{total_income:string,total_expense:string,net_cash_flow:string} */
    public function totals(int $userId, CarbonImmutable $from, CarbonImmutable $actualTo): array
    {
        if ($actualTo->lessThan($from)) {
            return ['total_income' => '0.00', 'total_expense' => '0.00', 'net_cash_flow' => '0.00'];
        }
        $row = $this->query($userId, $from, $actualTo)->selectRaw("COALESCE(SUM(t.amount) FILTER (WHERE t.transaction_type = 'INCOME'), 0)::numeric(15,2) AS income, COALESCE(SUM(t.amount) FILTER (WHERE t.transaction_type = 'EXPENSE'), 0)::numeric(15,2) AS expense")->first();
        $income = (string) $row->income;
        $expense = (string) $row->expense;

        return ['total_income' => $income, 'total_expense' => $expense, 'net_cash_flow' => bcsub($income, $expense, 2)];
    }

    public function expenseTotal(int $userId, CarbonImmutable $from, CarbonImmutable $to): string
    {
        $actualTo = $to->min(CarbonImmutable::now(config('finmate.business_timezone')));
        if ($actualTo->lessThan($from)) {
            return '0.00';
        }

        return (string) ($this->query($userId, $from, $actualTo)->where('t.transaction_type', 'EXPENSE')->sum('t.amount') ?: '0.00');
    }

    public function transactions(int $userId, CarbonImmutable $from, CarbonImmutable $actualTo): Collection
    {
        if ($actualTo->lessThan($from)) {
            return collect();
        }

        return $this->query($userId, $from, $actualTo)
            ->orderBy('t.transaction_date')->orderBy('t.transaction_id')
            ->get(['t.transaction_id', 't.account_id', 't.destination_account_id', 't.category_id', 't.transaction_type', 't.amount', 't.transaction_date', 't.recurring_occurrence_id']);
    }

    public function futureDatedCount(int $userId, CarbonImmutable $from, CarbonImmutable $to): int
    {
        $now = CarbonImmutable::now(config('finmate.business_timezone'));
        if ($to->lessThanOrEqualTo($now)) {
            return 0;
        }

        return DB::table('transactions as t')->join('accounts as a', 'a.account_id', '=', 't.account_id')
            ->where('a.user_id', $userId)->where('t.status', 'COMPLETED')
            ->where('t.transaction_date', '>=', $from->max($now)->utc())->where('t.transaction_date', '<=', $to->utc())
            ->whereIn('t.transaction_type', ['INCOME', 'EXPENSE'])->count();
    }
}
