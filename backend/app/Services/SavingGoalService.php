<?php

namespace App\Services;

use App\Exceptions\SavingGoalConflict;
use App\Models\Account;
use App\Models\GoalContribution;
use App\Models\SavingGoal;
use App\Models\Transaction;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Support\Arr;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class SavingGoalService
{
    public function __construct(
        private readonly FinancialLockService $locks,
        private readonly GoalBalanceService $balances,
        private readonly TransactionService $transactions,
        private readonly BudgetGoalAllocationSnapshotService $budgetSnapshots,
    ) {}

    public function create(User $user, array $data): SavingGoal
    {
        $this->assertDates($data['start_date'], $data['deadline'] ?? null);

        return DB::transaction(function () use ($user, $data): SavingGoal {
            $this->locks->lockUser($user->user_id);
            $this->budgetSnapshots->finalizeEndedForUser($user->user_id);
            $goal = SavingGoal::query()->create([...Arr::only($data, ['name', 'target_amount', 'start_date', 'deadline', 'description']), 'user_id' => $user->user_id, 'deadline' => $data['deadline'] ?? null, 'description' => $data['description'] ?? null, 'status' => 'IN_PROGRESS']);
            $this->budgetSnapshots->refreshUser($user->user_id);

            return $goal;
        });
    }

    public function update(User $user, SavingGoal $goal, array $data): SavingGoal
    {
        return DB::transaction(function () use ($user, $goal, $data): SavingGoal {
            $this->locks->lockUser($user->user_id);
            $this->budgetSnapshots->finalizeEndedForUser($user->user_id);
            $goal = SavingGoal::query()->where('user_id', $user->user_id)->whereKey($goal->goal_id)->lockForUpdate()->firstOrFail();
            if ($goal->status !== 'IN_PROGRESS') {
                throw new SavingGoalConflict('Chỉ mục tiêu đang thực hiện mới có thể chỉnh sửa.');
            }
            $start = $data['start_date'] ?? $goal->start_date->toDateString();
            $deadline = array_key_exists('deadline', $data) ? $data['deadline'] : $goal->deadline?->toDateString();
            $this->assertDates($start, $deadline);
            $target = (string) ($data['target_amount'] ?? $goal->target_amount);
            if (bccomp($target, $this->balances->savedAmount($goal), 2) < 0) {
                throw new SavingGoalConflict('Số tiền mục tiêu không thể thấp hơn số tiền đang dành riêng.');
            }
            $goal->update(Arr::only($data, ['name', 'target_amount', 'start_date', 'deadline', 'description']));
            $this->budgetSnapshots->refreshUser($user->user_id);

            return $goal->fresh();
        });
    }

    public function contribute(User $user, SavingGoal $goal, array $data): GoalContribution
    {
        return DB::transaction(function () use ($user, $goal, $data): GoalContribution {
            $this->locks->lockUserAndAccounts($user->user_id);
            $this->budgetSnapshots->finalizeEndedForUser($user->user_id);
            $goal = $this->lockedGoal($user, $goal->goal_id);
            if ($goal->status !== 'IN_PROGRESS') {
                throw new SavingGoalConflict('Không thể đóng góp vào mục tiêu đã hoàn thành hoặc hủy.');
            }
            $account = Account::query()->where('user_id', $user->user_id)->whereKey($data['account_id'])->lockForUpdate()->first();
            if ($account === null || $account->status !== 'ACTIVE') {
                throw ValidationException::withMessages(['account_id' => ['Tài khoản không thuộc user hoặc không ACTIVE.']]);
            }
            $available = (string) $this->balances->accountSummary($account)['available_balance'];
            if (bccomp($available, (string) $data['amount'], 2) < 0) {
                throw new SavingGoalConflict('Số dư khả dụng không đủ cho khoản đóng góp.');
            }
            $saved = $this->balances->savedAmount($goal);
            if (bccomp(bcadd($saved, (string) $data['amount'], 2), (string) $goal->target_amount, 2) > 0) {
                throw new SavingGoalConflict('Khoản đóng góp làm số tiền dành riêng vượt mục tiêu.');
            }

            $contribution = GoalContribution::query()->create([
                'goal_id' => $goal->goal_id, 'account_id' => $account->account_id, 'amount' => $data['amount'],
                'contribution_date' => $data['contribution_date'] ?? CarbonImmutable::now(config('finmate.business_timezone'))->toDateString(),
                'note' => $data['note'] ?? null, 'entry_type' => 'CONTRIBUTION', 'source_contribution_id' => null,
            ]);
            $this->budgetSnapshots->refreshUser($user->user_id);

            return $contribution;
        });
    }

    public function release(User $user, SavingGoal $goal, GoalContribution $contribution, array $data): GoalContribution
    {
        return DB::transaction(function () use ($user, $goal, $contribution, $data): GoalContribution {
            $this->locks->lockUserAndAccounts($user->user_id);
            $this->budgetSnapshots->finalizeEndedForUser($user->user_id);
            $goal = $this->lockedGoal($user, $goal->goal_id);
            $contribution = GoalContribution::query()->where('goal_id', $goal->goal_id)->whereKey($contribution->contribution_id)
                ->where('entry_type', 'CONTRIBUTION')->lockForUpdate()->firstOrFail();
            if ($goal->status !== 'IN_PROGRESS') {
                throw new SavingGoalConflict('Không thể giải phóng riêng lẻ từ mục tiêu đã kết thúc.');
            }
            if (bccomp((string) $data['amount'], $this->balances->remainingForContribution($contribution), 2) > 0) {
                throw new SavingGoalConflict('Số tiền giải phóng vượt phần còn dành riêng của contribution.');
            }

            $release = $this->createRelease($contribution, (string) $data['amount'], $data['contribution_date'] ?? null, $data['note'] ?? null);
            $this->budgetSnapshots->refreshUser($user->user_id);

            return $release;
        });
    }

    /** @return array{transactions: Collection, created: bool} */
    public function complete(User $user, SavingGoal $goal, array $data): array
    {
        return DB::transaction(function () use ($user, $goal, $data): array {
            $this->locks->lockUserAndAccounts($user->user_id);
            $this->budgetSnapshots->finalizeEndedForUser($user->user_id);
            $goal = $this->lockedGoal($user, $goal->goal_id);
            if ($goal->status === 'COMPLETED') {
                return ['transactions' => Transaction::query()->where('saving_goal_id', $goal->goal_id)->orderBy('transaction_id')->get(), 'created' => false];
            }
            if ($goal->status !== 'IN_PROGRESS') {
                throw new SavingGoalConflict('Mục tiêu đã hủy không thể hoàn thành.');
            }
            $saved = $this->balances->savedAmount($goal);
            if (bccomp($saved, (string) $goal->target_amount, 2) < 0) {
                throw new SavingGoalConflict('Chỉ có thể hoàn thành khi mục tiêu đã đạt đủ số tiền.');
            }
            $expenseTotal = '0.00';
            $reservedByAccount = $this->reservedByAccount($goal);
            foreach ($data['expenses'] as $expense) {
                $accountId = (int) $expense['account_id'];
                $expenseTotal = bcadd($expenseTotal, (string) $expense['amount'], 2);
                if (bccomp((string) $expense['amount'], $reservedByAccount[$accountId] ?? '0.00', 2) > 0) {
                    throw new SavingGoalConflict('Số tiền sử dụng vượt phần dành riêng từ tài khoản.');
                }
                $reservedByAccount[$accountId] = bcsub($reservedByAccount[$accountId], (string) $expense['amount'], 2);
            }
            if (bccomp($expenseTotal, $saved, 2) > 0) {
                throw new SavingGoalConflict('Tổng chi phí vượt số tiền đã dành riêng.');
            }

            $created = collect();
            foreach ($data['expenses'] as $expense) {
                $created->push($this->transactions->create($user, [
                    'account_id' => $expense['account_id'], 'category_id' => $expense['category_id'],
                    'saving_goal_id' => $goal->goal_id, 'transaction_type' => 'EXPENSE', 'amount' => $expense['amount'],
                    'transaction_date' => $expense['transaction_date'] ?? now(), 'note' => $expense['note'] ?? "Hoàn thành mục tiêu: {$goal->name}",
                    'location' => null, 'image' => null, 'destination_account_id' => null,
                ]));
            }
            $this->releaseAll($goal, 'Giải phóng khi hoàn thành mục tiêu');
            $goal->update(['status' => 'COMPLETED']);
            $this->budgetSnapshots->refreshUser($user->user_id);

            return ['transactions' => $created, 'created' => true];
        });
    }

    public function cancel(User $user, SavingGoal $goal): void
    {
        DB::transaction(function () use ($user, $goal): void {
            $this->locks->lockUserAndAccounts($user->user_id);
            $this->budgetSnapshots->finalizeEndedForUser($user->user_id);
            $goal = $this->lockedGoal($user, $goal->goal_id);
            if ($goal->status === 'COMPLETED') {
                throw new SavingGoalConflict('Mục tiêu đã hoàn thành không thể hủy.');
            }
            if ($goal->status === 'CANCELLED') {
                return;
            }
            $this->releaseAll($goal, 'Giải phóng khi hủy mục tiêu');
            $goal->update(['status' => 'CANCELLED']);
            $this->budgetSnapshots->refreshUser($user->user_id);
        });
    }

    private function lockedGoal(User $user, int $id): SavingGoal
    {
        return SavingGoal::query()->where('user_id', $user->user_id)->whereKey($id)->lockForUpdate()->firstOrFail();
    }

    private function releaseAll(SavingGoal $goal, string $note): void
    {
        $contributions = GoalContribution::query()->where('goal_id', $goal->goal_id)->where('entry_type', 'CONTRIBUTION')
            ->orderBy('contribution_id')->lockForUpdate()->get();
        foreach ($contributions as $contribution) {
            $remaining = $this->balances->remainingForContribution($contribution);
            if (bccomp($remaining, '0', 2) > 0) {
                $this->createRelease($contribution, $remaining, null, $note);
            }
        }
    }

    private function createRelease(GoalContribution $source, string $amount, ?string $date, ?string $note): GoalContribution
    {
        return GoalContribution::query()->create([
            'goal_id' => $source->goal_id, 'account_id' => $source->account_id, 'amount' => $amount,
            'contribution_date' => $date ?? CarbonImmutable::now(config('finmate.business_timezone'))->toDateString(),
            'note' => $note, 'entry_type' => 'RELEASE', 'source_contribution_id' => $source->contribution_id,
        ]);
    }

    private function reservedByAccount(SavingGoal $goal): array
    {
        return DB::table('goal_contributions')->where('goal_id', $goal->goal_id)->groupBy('account_id')
            ->selectRaw("account_id, SUM(CASE WHEN entry_type = 'CONTRIBUTION' THEN amount ELSE -amount END)::numeric(15,2) AS amount")
            ->pluck('amount', 'account_id')->map(fn ($value) => (string) $value)->all();
    }

    private function assertDates(string $start, ?string $deadline): void
    {
        if ($deadline !== null && $deadline < $start) {
            throw ValidationException::withMessages(['deadline' => ['Deadline phải bằng hoặc sau ngày bắt đầu.']]);
        }
    }
}
