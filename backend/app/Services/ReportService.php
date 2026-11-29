<?php

namespace App\Services;

use App\Models\Account;
use App\Models\Budget;
use App\Models\Category;
use App\Models\RecurringOccurrence;
use App\Models\SavingGoal;
use Carbon\CarbonImmutable;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

class ReportService
{
    public function __construct(
        private readonly ActualTransactionReportService $actual,
        private readonly GoalBalanceService $goalBalances,
        private readonly BudgetSummaryService $budgetSummaries,
        private readonly GoalPlanningService $goalPlanning,
        private readonly RecurringForecastService $recurringForecast,
    ) {}

    public function overview(int $userId, array $filters): array
    {
        $period = $this->actual->period($filters);
        $totals = $this->actual->totals($userId, $period['from'], $period['actual_to']);
        $accountRows = $this->goalBalances->userAccountSummaries($userId);
        $activeIds = Account::query()->where('user_id', $userId)->where('status', 'ACTIVE')->pluck('account_id')->flip();
        $active = $accountRows->filter(fn ($row) => $activeIds->has($row['account_id']));
        $today = CarbonImmutable::now($period['timezone'])->startOfDay();
        $budgets = Budget::query()->where('user_id', $userId)->where('status', 'ACTIVE')
            ->whereDate('start_date', '<=', $today)->whereDate('end_date', '>=', $today)->get();
        $goals = SavingGoal::query()->where('user_id', $userId)->where('status', 'IN_PROGRESS')->get();
        $forecast = $this->recurringForecast->forecast($userId);
        $budgetWarnings = $budgets->sum(fn (Budget $budget) => count($this->budgetSummaries->summarize($budget)['planning_warnings']));
        $goalWarnings = $goals->filter(fn (SavingGoal $goal) => in_array($this->goalPlanning->goalProjection($goal)['planning_status'], ['AT_RISK', 'NOT_FEASIBLE', 'OVERDUE'], true))->count();

        return [
            'period_metrics' => [...$this->periodMeta($period), ...$totals],
            'current_snapshot' => [
                'as_of' => CarbonImmutable::now($period['timezone'])->toIso8601String(),
                'total_current_balance' => $this->sumRows($active, 'current_balance'),
                'total_reserved_balance' => $this->sumRows($active, 'reserved_balance'),
                'total_available_balance' => $this->sumRows($active, 'available_balance'),
                'active_budgets' => $budgets->count(),
                'active_saving_goals' => $goals->count(),
                'upcoming_recurring_occurrences' => collect($forecast['events'])->where('kind', 'PROJECTED')->where('date', '>', $today->toDateString())->count(),
            ],
            'warning_summary' => [
                'budget_warnings' => $budgetWarnings,
                'goal_warnings' => $goalWarnings,
                'recurring_deficit_warnings' => count($forecast['warnings']),
                'reservation_shortfalls' => $active->where('reservation_shortfall', '!=', '0.00')->count(),
            ],
            'future_dated_transactions' => $this->actual->futureDatedCount($userId, $period['from'], $period['to']),
        ];
    }

    public function cashFlow(int $userId, array $filters): array
    {
        $period = $this->actual->period($filters);
        $groupBy = $filters['group_by'] ?? 'day';
        $transactions = $this->actual->transactions($userId, $period['from'], $period['actual_to']);
        $buckets = [];
        foreach ($transactions as $transaction) {
            if (! in_array($transaction->transaction_type, ['INCOME', 'EXPENSE'], true)) {
                continue;
            }
            $key = $this->periodKey(CarbonImmutable::parse($transaction->transaction_date)->setTimezone($period['timezone']), $groupBy);
            $buckets[$key] ??= ['income' => '0.00', 'expense' => '0.00'];
            $field = strtolower($transaction->transaction_type);
            $buckets[$key][$field] = bcadd($buckets[$key][$field], (string) $transaction->amount, 2);
        }
        $series = $this->periodKeys($period['from'], $period['to'], $groupBy)->map(function (string $key) use ($buckets): array {
            $income = $buckets[$key]['income'] ?? '0.00';
            $expense = $buckets[$key]['expense'] ?? '0.00';

            return ['period' => $key, 'income' => $income, 'expense' => $expense, 'net_cash_flow' => bcsub($income, $expense, 2)];
        })->values();

        return [...$this->periodMeta($period), 'group_by' => $groupBy, ...$this->actual->totals($userId, $period['from'], $period['actual_to']), 'time_series' => $series,
            'future_dated_transactions' => $this->actual->futureDatedCount($userId, $period['from'], $period['to'])];
    }

    public function categories(int $userId, array $filters): array
    {
        $period = $this->actual->period($filters);
        $type = $filters['type'] ?? 'EXPENSE';
        $transactions = $this->actual->transactions($userId, $period['from'], $period['actual_to'])->where('transaction_type', $type);
        $categories = Category::query()->where('user_id', $userId)->where('category_type', $type)->orderBy('category_id')->get()->keyBy('category_id');
        $direct = [];
        $counts = [];
        $uncategorized = '0.00';
        $uncategorizedCount = 0;
        foreach ($transactions as $transaction) {
            if ($transaction->category_id === null || ! $categories->has($transaction->category_id)) {
                $uncategorized = bcadd($uncategorized, (string) $transaction->amount, 2);
                $uncategorizedCount++;

                continue;
            }
            $id = (int) $transaction->category_id;
            $direct[$id] = bcadd($direct[$id] ?? '0.00', (string) $transaction->amount, 2);
            $counts[$id] = ($counts[$id] ?? 0) + 1;
        }
        $total = $transactions->reduce(fn (string $sum, $row) => bcadd($sum, (string) $row->amount, 2), '0.00');
        $aggregate = $direct;
        foreach ($direct as $id => $amount) {
            $parent = $categories->get($id)?->parent_category_id;
            $seen = [];
            while ($parent !== null && $categories->has($parent) && ! isset($seen[$parent])) {
                $seen[$parent] = true;
                $aggregate[$parent] = bcadd($aggregate[$parent] ?? '0.00', $amount, 2);
                $parent = $categories->get($parent)->parent_category_id;
            }
        }
        $tree = $this->categoryTree($categories, null, $direct, $aggregate, $counts, $total);

        return [...$this->periodMeta($period), 'transaction_type' => $type, 'total_amount' => $total, 'transaction_count' => $transactions->count(),
            'hierarchy' => $tree, 'uncategorized' => ['amount' => $uncategorized, 'transaction_count' => $uncategorizedCount,
                'percentage' => $this->percentage($uncategorized, $total)]];
    }

    public function accounts(int $userId, array $filters): array
    {
        $period = $this->actual->period($filters);
        $transactions = $this->actual->transactions($userId, $period['from'], $period['actual_to']);
        $flows = [];
        foreach ($transactions as $transaction) {
            $source = (int) $transaction->account_id;
            $flows[$source] ??= $this->emptyAccountFlow();
            if ($transaction->transaction_type === 'TRANSFER') {
                $flows[$source]['transfer_out'] = bcadd($flows[$source]['transfer_out'], (string) $transaction->amount, 2);
                $destination = (int) $transaction->destination_account_id;
                $flows[$destination] ??= $this->emptyAccountFlow();
                $flows[$destination]['transfer_in'] = bcadd($flows[$destination]['transfer_in'], (string) $transaction->amount, 2);
            } else {
                $field = strtolower($transaction->transaction_type);
                $flows[$source][$field] = bcadd($flows[$source][$field], (string) $transaction->amount, 2);
            }
        }
        $balances = $this->goalBalances->userAccountSummaries($userId)->keyBy('account_id');
        $items = Account::query()->where('user_id', $userId)->orderBy('account_id')->get()->map(function (Account $account) use ($flows, $balances): array {
            $flow = $flows[$account->account_id] ?? $this->emptyAccountFlow();
            $balance = $balances[$account->account_id];

            return ['account_id' => $account->account_id, 'account_name' => $account->account_name, 'account_type' => $account->account_type, 'status' => $account->status,
                ...$flow, 'net_cash_flow' => bcsub($flow['income'], $flow['expense'], 2),
                'current_balance' => $balance['current_balance'], 'reserved_balance' => $balance['reserved_balance'],
                'available_balance' => $balance['available_balance'], 'reservation_shortfall' => $balance['reservation_shortfall']];
        });

        return [...$this->periodMeta($period), 'accounts' => $items];
    }

    public function budgets(int $userId, array $filters): array
    {
        $period = $this->actual->period($filters);
        $items = Budget::query()->where('user_id', $userId)->whereDate('end_date', '>=', $period['from']->toDateString())
            ->whereDate('start_date', '<=', $period['to']->toDateString())->orderBy('start_date')->orderBy('budget_id')->get()
            ->map(fn (Budget $budget) => ['budget_id' => $budget->budget_id, 'name' => $budget->name, 'status' => $budget->status,
                'start_date' => $budget->start_date->toDateString(), 'end_date' => $budget->end_date->toDateString(),
                'summary' => $this->budgetSummaries->summarize($budget)]);

        return [...$this->periodMeta($period), 'budgets' => $items];
    }

    public function savingGoals(int $userId, array $filters): array
    {
        $period = $this->actual->period($filters);
        $groupBy = $filters['group_by'] ?? 'day';
        $goals = SavingGoal::query()->where('user_id', $userId)->orderBy('goal_id')->get();
        $goalIds = $goals->modelKeys();
        $entries = DB::table('goal_contributions')->whereIn('goal_id', $goalIds)
            ->whereDate('contribution_date', '<=', $period['to']->toDateString())->orderBy('contribution_date')->orderBy('contribution_id')->get();
        $accountShortfalls = $this->goalBalances->userAccountSummaries($userId)->keyBy('account_id');
        $items = $goals->map(function (SavingGoal $goal) use ($entries, $period, $groupBy, $accountShortfalls): array {
            $goalEntries = $entries->where('goal_id', $goal->goal_id);
            $running = '0.00';
            foreach ($goalEntries->where('contribution_date', '<', $period['from']->toDateString()) as $entry) {
                $running = $entry->entry_type === 'CONTRIBUTION' ? bcadd($running, (string) $entry->amount, 2) : bcsub($running, (string) $entry->amount, 2);
            }
            $events = [];
            foreach ($goalEntries->whereBetween('contribution_date', [$period['from']->toDateString(), $period['to']->toDateString()]) as $entry) {
                $key = $this->periodKey(CarbonImmutable::parse($entry->contribution_date, $period['timezone']), $groupBy);
                $events[$key] ??= '0.00';
                $events[$key] = $entry->entry_type === 'CONTRIBUTION' ? bcadd($events[$key], (string) $entry->amount, 2) : bcsub($events[$key], (string) $entry->amount, 2);
            }
            $series = $this->periodKeys($period['from'], $period['to'], $groupBy)->map(function (string $key) use (&$running, $events): array {
                $running = bcadd($running, $events[$key] ?? '0.00', 2);

                return ['period' => $key, 'actual_saved' => $running];
            })->values();
            $planning = $this->goalPlanning->goalProjection($goal);
            $accountIds = $goalEntries->pluck('account_id')->unique();
            $shortfalls = $accountIds->map(fn ($id) => $accountShortfalls->get($id))->filter(fn ($row) => $row && bccomp($row['reservation_shortfall'], '0', 2) > 0)->values();

            return ['goal_id' => $goal->goal_id, 'name' => $goal->name, 'target_amount' => (string) $goal->target_amount,
                'deadline' => $goal->deadline?->toDateString(), 'status' => $goal->status, ...$planning,
                'reservation_shortfalls' => $shortfalls, 'progress_time_series' => $series,
                'warnings' => in_array($planning['planning_status'], ['AT_RISK', 'NOT_FEASIBLE', 'OVERDUE'], true)
                    ? [['code' => 'GOAL_'.$planning['planning_status']]] : []];
        });

        return [...$this->periodMeta($period), 'group_by' => $groupBy, 'goals' => $items];
    }

    public function recurring(int $userId, array $filters): array
    {
        $period = $this->actual->period($filters);
        $actual = $this->actual->transactions($userId, $period['from'], $period['actual_to'])->whereNotNull('recurring_occurrence_id');
        $income = $actual->where('transaction_type', 'INCOME')->reduce(fn ($sum, $row) => bcadd($sum, (string) $row->amount, 2), '0.00');
        $expense = $actual->where('transaction_type', 'EXPENSE')->reduce(fn ($sum, $row) => bcadd($sum, (string) $row->amount, 2), '0.00');
        $today = CarbonImmutable::now($period['timezone'])->startOfDay();
        $owned = fn ($query) => $query->whereHas('schedule.account', fn ($account) => $account->where('user_id', $userId));
        $due = $owned(RecurringOccurrence::query()->where('status', 'PENDING'))->whereDate('occurrence_date', $today)->count();
        $overdue = $owned(RecurringOccurrence::query()->where('status', 'PENDING'))->whereDate('occurrence_date', '<', $today)->count();
        $forecast = $this->recurringForecast->forecast($userId);
        $upcoming = collect($forecast['events'])->where('kind', 'PROJECTED')->where('date', '>', $today->toDateString())->values();

        return [...$this->periodMeta($period), 'actual' => ['confirmed_income' => $income, 'confirmed_expense' => $expense,
            'net_cash_flow' => bcsub($income, $expense, 2), 'transaction_count' => $actual->count()],
            'occurrences' => ['upcoming_count' => $upcoming->count(), 'due_count' => $due, 'overdue_count' => $overdue],
            'forecast' => $forecast];
    }

    private function periodMeta(array $period): array
    {
        return ['timezone' => $period['timezone'], 'currency' => 'VND', 'date_from' => $period['from']->toDateString(),
            'date_to' => $period['to']->toDateString(), 'actual_through' => $period['actual_to']->toIso8601String()];
    }

    private function sumRows(Collection $rows, string $field): string
    {
        return $rows->reduce(fn (string $sum, $row) => bcadd($sum, (string) $row[$field], 2), '0.00');
    }

    private function emptyAccountFlow(): array
    {
        return ['income' => '0.00', 'expense' => '0.00', 'transfer_in' => '0.00', 'transfer_out' => '0.00'];
    }

    private function percentage(string $amount, string $total): string
    {
        return bccomp($total, '0', 2) === 0 ? '0.00' : bcdiv(bcmul($amount, '100', 4), $total, 2);
    }

    private function categoryTree(Collection $categories, ?int $parent, array $direct, array $aggregate, array $counts, string $total): array
    {
        return $categories->filter(fn (Category $category) => $category->parent_category_id === $parent)
            ->map(fn (Category $category) => [
                'category_id' => $category->category_id, 'category_name' => $category->category_name,
                'direct_amount' => $direct[$category->category_id] ?? '0.00',
                'aggregate_amount' => $aggregate[$category->category_id] ?? '0.00',
                'percentage' => $this->percentage($aggregate[$category->category_id] ?? '0.00', $total),
                'direct_transaction_count' => $counts[$category->category_id] ?? 0,
                'children' => $this->categoryTree($categories, $category->category_id, $direct, $aggregate, $counts, $total),
            ])->values()->all();
    }

    private function periodKey(CarbonImmutable $date, string $groupBy): string
    {
        return match ($groupBy) {
            'year' => $date->format('Y'), 'month' => $date->format('Y-m'), default => $date->format('Y-m-d')
        };
    }

    private function periodKeys(CarbonImmutable $from, CarbonImmutable $to, string $groupBy): Collection
    {
        $cursor = match ($groupBy) {
            'year' => $from->startOfYear(), 'month' => $from->startOfMonth(), default => $from->startOfDay()
        };
        $end = match ($groupBy) {
            'year' => $to->startOfYear(), 'month' => $to->startOfMonth(), default => $to->startOfDay()
        };
        $keys = collect();
        while ($cursor->lessThanOrEqualTo($end)) {
            $keys->push($this->periodKey($cursor, $groupBy));
            $cursor = match ($groupBy) {
                'year' => $cursor->addYear(), 'month' => $cursor->addMonth(), default => $cursor->addDay()
            };
        }

        return $keys;
    }
}
