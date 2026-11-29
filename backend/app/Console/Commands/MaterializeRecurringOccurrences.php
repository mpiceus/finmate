<?php

namespace App\Console\Commands;

use App\Services\OccurrenceMaterializationService;
use Illuminate\Console\Command;

class MaterializeRecurringOccurrences extends Command
{
    protected $signature = 'finmate:materialize-recurring';

    protected $description = 'Materialize overdue and next-30-day recurring occurrences without creating transactions';

    public function handle(OccurrenceMaterializationService $service): int
    {
        $created = $service->materializeAll();
        $this->info("Materialized {$created} recurring occurrence(s).");

        return self::SUCCESS;
    }
}
