<?php

namespace App\Console\Commands;

use App\Models\RecurringSchedule;
use App\Services\OccurrenceMaterializationService;
use Illuminate\Console\Command;

class MaterializeRecurringOccurrences extends Command
{
    protected $signature = 'finmate:materialize-recurring';

    protected $description = 'Materialize overdue and next-30-day recurring occurrences without creating transactions';

    public function handle(OccurrenceMaterializationService $service): int
    {
        $created = 0;
        $userIds = RecurringSchedule::query()->where('recurring_schedules.status', 'ACTIVE')->join('accounts', 'accounts.account_id', '=', 'recurring_schedules.account_id')
            ->distinct()->orderBy('accounts.user_id')->pluck('accounts.user_id');
        foreach ($userIds as $userId) {
            $created += $service->materializeForUser((int) $userId);
        }
        $this->info("Materialized {$created} recurring occurrence(s).");

        return self::SUCCESS;
    }
}
