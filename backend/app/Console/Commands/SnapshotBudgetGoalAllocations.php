<?php

namespace App\Console\Commands;

use App\Models\Budget;
use App\Services\BudgetGoalAllocationSnapshotService;
use Illuminate\Console\Command;

class SnapshotBudgetGoalAllocations extends Command
{
    protected $signature = 'finmate:snapshot-budget-goals';

    protected $description = 'Refresh active Budget-Goal projections and finalize ended Budget snapshots';

    public function handle(BudgetGoalAllocationSnapshotService $snapshots): int
    {
        Budget::query()->distinct()->orderBy('user_id')->pluck('user_id')->each(
            fn ($userId) => $snapshots->refreshUser((int) $userId),
        );

        return self::SUCCESS;
    }
}
