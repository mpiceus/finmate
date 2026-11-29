<?php

namespace App\Services;

use App\Exceptions\RecurringConflict;
use App\Models\Account;
use App\Models\Category;
use App\Models\RecurringOccurrence;
use App\Models\RecurringSchedule;
use App\Models\RecurringSchedulePause;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class RecurringScheduleService
{
    public function __construct(
        private readonly FinancialLockService $locks,
        private readonly CategoryAvailabilityService $availability,
        private readonly RecurrenceCalculator $calculator,
        private readonly OccurrenceMaterializationService $materializer,
    ) {}

    public function create(User $user, array $data): RecurringSchedule
    {
        return DB::transaction(function () use ($user, $data): RecurringSchedule {
            $this->locks->lockUser($user->user_id);
            $this->validateReferences($user->user_id, $data);
            $today = $this->materializer->today();
            $anchor = $this->date($data['start_date']);
            $next = $this->calculator->nextOnOrAfter($anchor, $data['frequency'], $today);
            $status = isset($data['end_date']) && $next->greaterThan($this->date($data['end_date'])) ? 'COMPLETED' : 'ACTIVE';
            $schedule = RecurringSchedule::query()->create([
                ...Arr::only($data, ['account_id', 'category_id', 'name', 'transaction_type', 'amount', 'frequency', 'start_date', 'end_date']),
                'end_date' => $data['end_date'] ?? null,
                'next_occurrence' => $next->toDateString(),
                'status' => $status,
                'revision' => 1,
            ]);
            if ($status === 'ACTIVE') {
                $this->materializer->materializeLocked($schedule, $today->addDays((int) config('finmate.recurring_forecast_days')));
            }

            return $schedule->fresh();
        });
    }

    public function update(User $user, RecurringSchedule $schedule, array $data): RecurringSchedule
    {
        return DB::transaction(function () use ($user, $schedule, $data): RecurringSchedule {
            $this->locks->lockUser($user->user_id);
            $schedule = RecurringSchedule::query()->whereKey($schedule->schedule_id)->lockForUpdate()->firstOrFail();
            $this->materializer->materializeLocked($schedule, $this->materializer->today());
            $final = array_merge(Arr::only($schedule->getAttributes(), [
                'account_id', 'category_id', 'name', 'transaction_type', 'amount', 'frequency', 'start_date', 'end_date',
            ]), $data);
            $this->validateReferences($user->user_id, $final);
            $schedule->fill(Arr::only($data, ['account_id', 'category_id', 'name', 'amount', 'frequency', 'start_date', 'end_date']));
            $schedule->revision++;
            $schedule->save();
            $this->reconcileFuture($schedule);

            return $schedule->fresh();
        });
    }

    public function pause(User $user, RecurringSchedule $schedule): RecurringSchedule
    {
        return DB::transaction(function () use ($user, $schedule): RecurringSchedule {
            $this->locks->lockUser($user->user_id);
            $schedule = RecurringSchedule::query()->whereKey($schedule->schedule_id)->lockForUpdate()->firstOrFail();
            if ($schedule->status === 'PAUSED') {
                return $schedule;
            }
            if ($schedule->status === 'COMPLETED') {
                throw new RecurringConflict('Lịch đã hoàn tất không thể tạm dừng.');
            }
            $today = $this->materializer->today();
            $this->materializer->materializeLocked($schedule, $today);
            RecurringOccurrence::query()->where('schedule_id', $schedule->schedule_id)->where('status', 'PENDING')
                ->whereDate('occurrence_date', '>', $today)->update(['status' => 'SUPPRESSED', 'suppression_reason' => 'PAUSE']);
            RecurringSchedulePause::query()->create(['schedule_id' => $schedule->schedule_id, 'paused_at' => $today->toDateString()]);
            $schedule->update(['status' => 'PAUSED']);

            return $schedule->fresh();
        });
    }

    public function resume(User $user, RecurringSchedule $schedule): RecurringSchedule
    {
        return DB::transaction(function () use ($user, $schedule): RecurringSchedule {
            $this->locks->lockUser($user->user_id);
            $schedule = RecurringSchedule::query()->whereKey($schedule->schedule_id)->lockForUpdate()->firstOrFail();
            if ($schedule->status === 'ACTIVE') {
                return $schedule;
            }
            if ($schedule->status === 'COMPLETED') {
                throw new RecurringConflict('Lịch đã hoàn tất không thể tiếp tục.');
            }
            $today = $this->materializer->today();
            RecurringSchedulePause::query()->where('schedule_id', $schedule->schedule_id)->whereNull('resumed_at')
                ->lockForUpdate()->firstOrFail()->update(['resumed_at' => $today->toDateString()]);
            RecurringOccurrence::query()->where('schedule_id', $schedule->schedule_id)
                ->where('status', 'SUPPRESSED')->where('suppression_reason', 'PAUSE')
                ->whereDate('occurrence_date', '>=', $today)
                ->update(['status' => 'PENDING', 'suppression_reason' => null]);
            $anchor = $this->date($schedule->start_date->toDateString());
            $next = $this->calculator->nextOnOrAfter($anchor, $schedule->frequency, $today);
            $schedule->update(['status' => 'ACTIVE', 'next_occurrence' => $next->toDateString()]);
            $this->materializer->materializeLocked($schedule, $today->addDays((int) config('finmate.recurring_forecast_days')));

            return $schedule->fresh();
        });
    }

    private function reconcileFuture(RecurringSchedule $schedule): void
    {
        $today = $this->materializer->today();
        $anchor = $this->date($schedule->start_date->toDateString());
        $end = $schedule->end_date ? $this->date($schedule->end_date->toDateString()) : null;
        if ($schedule->status === 'PAUSED') {
            RecurringOccurrence::query()->where('schedule_id', $schedule->schedule_id)->where('status', 'PENDING')
                ->whereDate('occurrence_date', '>', $today)->update(['status' => 'SUPPRESSED', 'suppression_reason' => 'SCHEDULE_EDIT']);
            $schedule->update(['next_occurrence' => $this->calculator->nextOnOrAfter($anchor, $schedule->frequency, $today)->toDateString()]);

            return;
        }

        $through = $today->addDays((int) config('finmate.recurring_forecast_days'));
        $dates = collect($this->calculator->datesBetween($anchor, $schedule->frequency, $today->addDay(), $through, $end))
            ->map->toDateString()->flip();
        $future = RecurringOccurrence::query()->where('schedule_id', $schedule->schedule_id)
            ->whereDate('occurrence_date', '>', $today)->orderBy('occurrence_date')->lockForUpdate()->get();

        foreach ($future as $occurrence) {
            $date = $occurrence->occurrence_date->toDateString();
            if ($occurrence->status === 'PENDING' && ! $dates->has($date)) {
                $occurrence->update(['status' => 'SUPPRESSED', 'suppression_reason' => 'SCHEDULE_EDIT']);
            } elseif ($dates->has($date) && ($occurrence->status === 'PENDING' || ($occurrence->status === 'SUPPRESSED' && $occurrence->suppression_reason === 'SCHEDULE_EDIT'))) {
                $occurrence->update($this->materializer->snapshot($schedule, $this->date($date)));
            }
        }

        foreach ($dates->keys() as $date) {
            if (! RecurringOccurrence::query()->where('schedule_id', $schedule->schedule_id)->whereDate('occurrence_date', $date)->exists()) {
                RecurringOccurrence::query()->create($this->materializer->snapshot($schedule, $this->date($date)));
            }
        }

        $next = $this->calculator->nextAfter($anchor, $schedule->frequency, $through);
        $status = $end !== null && $next->greaterThan($end) ? 'COMPLETED' : ($schedule->status === 'PAUSED' ? 'PAUSED' : 'ACTIVE');
        $schedule->update(['next_occurrence' => $next->toDateString(), 'status' => $status]);
    }

    private function validateReferences(int $userId, array $data): void
    {
        if (! empty($data['end_date']) && $this->date($data['end_date'])->lessThan($this->date($data['start_date']))) {
            throw ValidationException::withMessages(['end_date' => ['Ngày kết thúc phải bằng hoặc sau ngày bắt đầu.']]);
        }
        $account = Account::query()->where('user_id', $userId)->whereKey($data['account_id'])->first();
        if ($account === null || $account->status !== 'ACTIVE') {
            throw ValidationException::withMessages(['account_id' => ['Tài khoản không thuộc user hoặc không ACTIVE.']]);
        }
        $category = Category::query()->where('user_id', $userId)->whereKey($data['category_id'])->first();
        if ($category === null || $category->category_type !== $data['transaction_type']) {
            throw ValidationException::withMessages(['category_id' => ['Category không thuộc user hoặc không đúng loại.']]);
        }
        if (! $this->availability->isAvailableForTransactions($category)) {
            throw ValidationException::withMessages(['category_id' => ['Category không khả dụng.']]);
        }
    }

    private function date(string $date): CarbonImmutable
    {
        return CarbonImmutable::parse($date, config('finmate.business_timezone'))->startOfDay();
    }
}
