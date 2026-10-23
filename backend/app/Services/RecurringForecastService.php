<?php

namespace App\Services;

use App\Models\Account;
use App\Models\RecurringOccurrence;
use App\Models\RecurringSchedule;
use App\Models\Transaction;
use Carbon\CarbonImmutable;
use Illuminate\Support\Collection;

class RecurringForecastService
{
    public function __construct(
        private readonly AccountBalanceService $balances,
        private readonly RecurrenceCalculator $calculator,
    ) {}

    /** @return array<string, mixed> */
    public function forecast(int $userId, ?int $accountId = null): array
    {
        $timezone = config('finmate.business_timezone');
        $now = CarbonImmutable::now($timezone);
        $today = $now->startOfDay();
        $through = $today->addDays((int) config('finmate.recurring_forecast_days'));
        $accounts = Account::query()->where('user_id', $userId)
            ->when($accountId, fn ($query) => $query->whereKey($accountId))->orderBy('account_id')->get();
        $this->balances->attach($accounts);
        $running = $accounts->mapWithKeys(fn (Account $account) => [$account->account_id => (string) $account->current_balance])->all();
        $ids = $accounts->modelKeys();

        $actual = Transaction::query()
            ->where('status', 'COMPLETED')->where(function ($query) use ($ids): void {
                $query->whereIn('account_id', $ids)->orWhereIn('destination_account_id', $ids);
            })
            ->where('transaction_date', '>', now())
            ->where('transaction_date', '<=', $through->endOfDay()->utc())
            ->orderBy('transaction_date')->orderBy('transaction_id')->get();
        $projected = $this->projected($userId, $ids, $today, $through);

        $events = collect();
        foreach ($actual as $transaction) {
            $events->push([
                'kind' => 'ACTUAL',
                'date' => CarbonImmutable::parse($transaction->transaction_date)->setTimezone($timezone)->toDateString(),
                'order' => 0,
                'id' => $transaction->transaction_id,
                'type' => $transaction->transaction_type,
                'amount' => (string) $transaction->amount,
                'account_id' => (int) $transaction->account_id,
                'destination_account_id' => $transaction->destination_account_id === null ? null : (int) $transaction->destination_account_id,
                'transaction_id' => $transaction->transaction_id,
                'occurrence_id' => $transaction->recurring_occurrence_id,
                'name' => null,
            ]);
        }
        foreach ($projected as $item) {
            $events->push([
                ...$item,
                'kind' => 'PROJECTED',
                'order' => $item['type'] === 'INCOME' ? 1 : 2,
                'destination_account_id' => null,
                'transaction_id' => null,
            ]);
        }
        $events = $events->sortBy(fn ($event) => sprintf('%s-%d-%020d', $event['date'], $event['order'], $event['id']))->values();

        $warnings = [];
        $processed = [];
        foreach ($events as $event) {
            $source = $event['account_id'];
            if (array_key_exists($source, $running)) {
                $running[$source] = $event['type'] === 'INCOME'
                    ? bcadd($running[$source], $event['amount'], 2)
                    : bcsub($running[$source], $event['amount'], 2);
            }
            if ($event['type'] === 'TRANSFER' && isset($running[$event['destination_account_id']])) {
                $running[$event['destination_account_id']] = bcadd($running[$event['destination_account_id']], $event['amount'], 2);
            }
            $event['projected_balance'] = $running[$source] ?? null;
            if ($event['kind'] === 'PROJECTED' && $event['type'] === 'EXPENSE' && isset($running[$source]) && bccomp($running[$source], '0', 2) < 0) {
                $warnings[] = [
                    'account_id' => $source,
                    'occurrence_id' => $event['occurrence_id'],
                    'schedule_id' => $event['schedule_id'],
                    'expected_date' => $event['date'],
                    'schedule_name' => $event['name'],
                    'projected_balance' => $running[$source],
                    'deficit_amount' => bcsub('0', $running[$source], 2),
                ];
            }
            $processed[] = $event;
        }

        return [
            'timezone' => $timezone,
            'from' => $today->toDateString(),
            'through' => $through->toDateString(),
            'accounts' => $accounts->map(fn (Account $account) => [
                'account_id' => $account->account_id,
                'current_balance' => (string) $account->current_balance,
                'projected_balance' => $running[$account->account_id],
            ])->values(),
            'events' => $processed,
            'warnings' => $warnings,
        ];
    }

    /** @return Collection<int, array<string, mixed>> */
    private function projected(int $userId, array $accountIds, CarbonImmutable $from, CarbonImmutable $through): Collection
    {
        $persisted = RecurringOccurrence::query()
            ->where('status', 'PENDING')->whereIn('snapshot_account_id', $accountIds)
            ->whereBetween('occurrence_date', [$from->toDateString(), $through->toDateString()])
            ->whereHas('schedule.account', fn ($query) => $query->where('user_id', $userId))->get();
        $items = $persisted->map(fn (RecurringOccurrence $occurrence) => [
            'id' => $occurrence->occurrence_id,
            'occurrence_id' => $occurrence->occurrence_id,
            'schedule_id' => $occurrence->schedule_id,
            'date' => $occurrence->occurrence_date->toDateString(),
            'type' => $occurrence->snapshot_type,
            'amount' => (string) $occurrence->snapshot_amount,
            'account_id' => (int) $occurrence->snapshot_account_id,
            'name' => $occurrence->snapshot_name,
            'materialized' => true,
        ]);

        $known = RecurringOccurrence::query()
            ->whereHas('schedule.account', fn ($query) => $query->where('user_id', $userId))
            ->whereBetween('occurrence_date', [$from->toDateString(), $through->toDateString()])
            ->get(['schedule_id', 'occurrence_date'])
            ->mapWithKeys(fn ($row) => [$row->schedule_id.'|'.$row->occurrence_date->toDateString() => true]);

        $schedules = RecurringSchedule::query()->where('status', 'ACTIVE')->whereIn('account_id', $accountIds)
            ->whereHas('account', fn ($query) => $query->where('user_id', $userId))->orderBy('schedule_id')->get();
        foreach ($schedules as $schedule) {
            $anchor = CarbonImmutable::parse($schedule->start_date->toDateString(), config('finmate.business_timezone'));
            $end = $schedule->end_date ? CarbonImmutable::parse($schedule->end_date->toDateString(), config('finmate.business_timezone')) : null;
            foreach ($this->calculator->datesBetween($anchor, $schedule->frequency, $from, $through, $end) as $date) {
                if ($known->has($schedule->schedule_id.'|'.$date->toDateString())) {
                    continue;
                }
                $virtualId = -((int) ($schedule->schedule_id * 100000) + $date->dayOfYear);
                $items->push([
                    'id' => $virtualId,
                    'occurrence_id' => null,
                    'schedule_id' => $schedule->schedule_id,
                    'date' => $date->toDateString(),
                    'type' => $schedule->transaction_type,
                    'amount' => (string) $schedule->amount,
                    'account_id' => (int) $schedule->account_id,
                    'name' => $schedule->name,
                    'materialized' => false,
                ]);
            }
        }

        return $items;
    }
}
