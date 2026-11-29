<?php

namespace App\Services;

use App\Exceptions\RecurringConflict;
use App\Models\RecurringOccurrence;
use App\Models\RecurringSchedule;
use App\Models\User;
use Illuminate\Support\Facades\DB;

class RecurringOccurrenceService
{
    public function __construct(private readonly FinancialLockService $locks) {}

    public function skip(User $user, RecurringOccurrence $occurrence): RecurringOccurrence
    {
        return $this->transition($user, $occurrence, 'SKIPPED');
    }

    public function reopen(User $user, RecurringOccurrence $occurrence): RecurringOccurrence
    {
        return $this->transition($user, $occurrence, 'PENDING');
    }

    private function transition(User $user, RecurringOccurrence $occurrence, string $target): RecurringOccurrence
    {
        return DB::transaction(function () use ($user, $occurrence, $target): RecurringOccurrence {
            $this->locks->lockUser($user->user_id);
            RecurringSchedule::query()->whereKey($occurrence->schedule_id)->lockForUpdate()->firstOrFail();
            $occurrence = RecurringOccurrence::query()->whereKey($occurrence->occurrence_id)->lockForUpdate()->firstOrFail();

            if ($target === 'SKIPPED') {
                if ($occurrence->status === 'CONFIRMED') {
                    throw new RecurringConflict('Không thể bỏ qua kỳ đã xác nhận.');
                }
                if ($occurrence->status === 'SUPPRESSED') {
                    throw new RecurringConflict('Kỳ đã bị loại khỏi lịch xử lý.');
                }
            } elseif ($occurrence->status !== 'SKIPPED') {
                if ($occurrence->status === 'PENDING') {
                    return $occurrence;
                }
                throw new RecurringConflict('Chỉ kỳ đã bỏ qua mới có thể mở lại.');
            }

            $occurrence->update(['status' => $target, 'suppression_reason' => null]);

            return $occurrence->fresh();
        });
    }
}
