<?php

namespace App\Services;

use App\Exceptions\BudgetConflict;
use App\Models\Budget;
use App\Models\User;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class BudgetService
{
    public function __construct(
        private readonly FinancialLockService $locks,
        private readonly BudgetGoalAllocationSnapshotService $goalSnapshots,
    ) {}

    public function create(User $user, array $data): Budget
    {
        return DB::transaction(function () use ($user, $data): Budget {
            $this->locks->lockUser($user->user_id);
            $this->assertDates($data['start_date'], $data['end_date']);
            $this->assertNoActiveOverlap($user->user_id, $data['start_date'], $data['end_date']);

            $budget = Budget::query()->create([
                ...Arr::only($data, ['name', 'limit_amount', 'start_date', 'end_date', 'alert_threshold']),
                'user_id' => $user->user_id,
                'alert_threshold' => $data['alert_threshold'] ?? '80.00',
                'status' => 'ACTIVE',
            ]);
            $this->goalSnapshots->refreshUser($user->user_id);

            return $budget;
        });
    }

    public function update(User $user, Budget $budget, array $data): Budget
    {
        return DB::transaction(function () use ($user, $budget, $data): Budget {
            $this->locks->lockUser($user->user_id);
            $budget = Budget::query()->where('user_id', $user->user_id)->whereKey($budget->budget_id)
                ->lockForUpdate()->firstOrFail();
            $start = $data['start_date'] ?? $budget->start_date->toDateString();
            $end = $data['end_date'] ?? $budget->end_date->toDateString();
            $status = $data['status'] ?? $budget->status;
            $this->assertDates($start, $end);
            if ($status === 'ACTIVE') {
                $this->assertNoActiveOverlap($user->user_id, $start, $end, $budget->budget_id);
            }
            $budget->update(Arr::only($data, ['name', 'limit_amount', 'start_date', 'end_date', 'alert_threshold', 'status']));
            $this->goalSnapshots->refreshUser($user->user_id);

            return $budget->fresh();
        });
    }

    public function deactivate(User $user, Budget $budget): void
    {
        DB::transaction(function () use ($user, $budget): void {
            $this->locks->lockUser($user->user_id);
            Budget::query()->where('user_id', $user->user_id)->whereKey($budget->budget_id)
                ->lockForUpdate()->firstOrFail()->update(['status' => 'INACTIVE']);
            $this->goalSnapshots->refreshUser($user->user_id);
        });
    }

    private function assertDates(string $start, string $end): void
    {
        if ($end < $start) {
            throw ValidationException::withMessages(['end_date' => ['Ngày kết thúc phải bằng hoặc sau ngày bắt đầu.']]);
        }
    }

    private function assertNoActiveOverlap(int $userId, string $start, string $end, ?int $exceptId = null): void
    {
        $overlap = Budget::query()->where('user_id', $userId)->where('status', 'ACTIVE')
            ->when($exceptId, fn ($query) => $query->whereKeyNot($exceptId))
            ->whereDate('start_date', '<=', $end)->whereDate('end_date', '>=', $start)->exists();
        if ($overlap) {
            throw new BudgetConflict('Khoảng thời gian Budget chồng lấn với một Budget ACTIVE khác.');
        }
    }
}
