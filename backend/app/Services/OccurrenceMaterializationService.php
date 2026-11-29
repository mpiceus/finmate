<?php

namespace App\Services;

use App\Models\RecurringOccurrence;
use App\Models\RecurringSchedule;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\DB;

class OccurrenceMaterializationService
{
    public function __construct(
        private readonly RecurrenceCalculator $calculator,
        private readonly FinancialLockService $locks,
    ) {}

    public function materializeForUser(int $userId, ?CarbonImmutable $through = null): int
    {
        return DB::transaction(function () use ($userId, $through): int {
            $this->locks->lockUser($userId);
            $schedules = RecurringSchedule::query()
                ->where('status', 'ACTIVE')
                ->whereHas('account', fn ($query) => $query->where('user_id', $userId))
                ->orderBy('schedule_id')->lockForUpdate()->get();
            $through ??= $this->today()->addDays((int) config('finmate.recurring_forecast_days'));

            return $schedules->sum(fn (RecurringSchedule $schedule) => $this->materializeLocked($schedule, $through));
        });
    }

    public function materializeAll(?CarbonImmutable $through = null): int
    {
        $created = 0;
        $userIds = RecurringSchedule::query()
            ->where('recurring_schedules.status', 'ACTIVE')
            ->join('accounts', 'accounts.account_id', '=', 'recurring_schedules.account_id')
            ->distinct()
            ->orderBy('accounts.user_id')
            ->pluck('accounts.user_id');

        foreach ($userIds as $userId) {
            $created += $this->materializeForUser((int) $userId, $through);
        }

        return $created;
    }

    public function materializeLocked(RecurringSchedule $schedule, CarbonImmutable $through): int
    {
        if ($schedule->status !== 'ACTIVE') {
            return 0;
        }

        $anchor = CarbonImmutable::parse($schedule->start_date->toDateString(), config('finmate.business_timezone'));
        $end = $schedule->end_date === null
            ? null
            : CarbonImmutable::parse($schedule->end_date->toDateString(), config('finmate.business_timezone'));
        $cursor = CarbonImmutable::parse($schedule->next_occurrence->toDateString(), config('finmate.business_timezone'));
        $created = 0;

        while ($cursor->lessThanOrEqualTo($through) && ($end === null || $cursor->lessThanOrEqualTo($end))) {
            if (! RecurringOccurrence::query()->where('schedule_id', $schedule->schedule_id)->whereDate('occurrence_date', $cursor)->exists()) {
                RecurringOccurrence::query()->create($this->snapshot($schedule, $cursor));
                $created++;
            }
            $cursor = $this->calculator->nextAfter($anchor, $schedule->frequency, $cursor);
        }

        $updates = ['next_occurrence' => $cursor->toDateString()];
        if ($end !== null && $cursor->greaterThan($end)) {
            $updates['status'] = 'COMPLETED';
        }
        $schedule->update($updates);

        return $created;
    }

    /** @return array<string, mixed> */
    public function snapshot(RecurringSchedule $schedule, CarbonImmutable $date): array
    {
        return [
            'schedule_id' => $schedule->schedule_id,
            'occurrence_date' => $date->toDateString(),
            'status' => 'PENDING',
            'suppression_reason' => null,
            'schedule_revision' => $schedule->revision,
            'snapshot_name' => $schedule->name,
            'snapshot_type' => $schedule->transaction_type,
            'snapshot_amount' => $schedule->amount,
            'snapshot_account_id' => $schedule->account_id,
            'snapshot_category_id' => $schedule->category_id,
        ];
    }

    public function today(): CarbonImmutable
    {
        return CarbonImmutable::now(config('finmate.business_timezone'))->startOfDay();
    }
}
