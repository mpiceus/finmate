<?php

namespace App\Services;

use App\Exceptions\RecurringConflict;
use App\Exceptions\TransactionConflict;
use App\Models\Account;
use App\Models\Category;
use App\Models\RecurringOccurrence;
use App\Models\RecurringSchedule;
use App\Models\Transaction;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class TransactionService
{
    public function __construct(
        private readonly AccountBalanceService $balances,
        private readonly CategoryAvailabilityService $categoryAvailability,
        private readonly FinancialLockService $locks,
    ) {}

    public function create(User $user, array $data): Transaction
    {
        return DB::transaction(function () use ($user, $data): Transaction {
            $this->locks->lockUserAndAccounts($user->user_id);

            return $this->createAfterLock($user->user_id, $data);
        });
    }

    /** @return array{transaction: Transaction, created: bool} */
    public function confirmOccurrence(User $user, int $occurrenceId, array $overrides): array
    {
        return DB::transaction(function () use ($user, $occurrenceId, $overrides): array {
            $this->locks->lockUserAndAccounts($user->user_id);
            $candidate = RecurringOccurrence::query()->whereKey($occurrenceId)
                ->whereHas('schedule.account', fn ($query) => $query->where('user_id', $user->user_id))
                ->firstOrFail();
            RecurringSchedule::query()->whereKey($candidate->schedule_id)->lockForUpdate()->firstOrFail();
            $occurrence = RecurringOccurrence::query()->whereKey($occurrenceId)->lockForUpdate()->firstOrFail();

            if (in_array($occurrence->status, ['SKIPPED', 'SUPPRESSED'], true)) {
                throw new RecurringConflict('Kỳ này không ở trạng thái có thể xác nhận.');
            }

            $data = $this->confirmationData($occurrence, $overrides);
            if ($occurrence->status === 'CONFIRMED') {
                $existing = Transaction::query()->where('recurring_occurrence_id', $occurrence->occurrence_id)
                    ->where('status', 'COMPLETED')->lockForUpdate()->first();
                if ($existing === null) {
                    throw new RecurringConflict('Kỳ đã xác nhận nhưng không có giao dịch hiệu lực.');
                }
                if (! $this->sameConfirmation($existing, $data)) {
                    throw new RecurringConflict('Kỳ đã được xác nhận với dữ liệu khác.');
                }

                return ['transaction' => $existing, 'created' => false];
            }

            $transaction = $this->createAfterLock($user->user_id, $data);
            $occurrence->update(['status' => 'CONFIRMED', 'suppression_reason' => null]);

            return ['transaction' => $transaction, 'created' => true];
        });
    }

    public function update(User $user, Transaction $transaction, array $data): Transaction
    {
        return DB::transaction(function () use ($user, $transaction, $data): Transaction {
            $this->locks->lockUserAndAccounts($user->user_id);
            $transaction = Transaction::query()->whereKey($transaction->transaction_id)->lockForUpdate()->firstOrFail();
            if ($transaction->saving_goal_id !== null) {
                throw new TransactionConflict('Giao dịch hoàn thành mục tiêu không thể sửa riêng lẻ.');
            }
            if ($transaction->status === 'CANCELLED') {
                throw new TransactionConflict('Giao dịch đã hủy không thể chỉnh sửa.');
            }

            $final = array_merge(Arr::only($transaction->getAttributes(), [
                'account_id', 'category_id', 'transaction_type', 'amount', 'transaction_date',
                'note', 'location', 'image', 'destination_account_id',
            ]), $data);
            $this->validateReferences($user->user_id, $final);
            $transaction->update($data);
            $this->balances->assertNonNegativeTimeline($user->user_id);

            return $transaction->fresh();
        });
    }

    public function cancel(User $user, Transaction $transaction): void
    {
        DB::transaction(function () use ($user, $transaction): void {
            $this->locks->lockUserAndAccounts($user->user_id);
            $occurrence = null;
            if ($transaction->recurring_occurrence_id !== null) {
                $candidate = RecurringOccurrence::query()->whereKey($transaction->recurring_occurrence_id)
                    ->whereHas('schedule.account', fn ($query) => $query->where('user_id', $user->user_id))
                    ->firstOrFail();
                RecurringSchedule::query()->whereKey($candidate->schedule_id)->lockForUpdate()->firstOrFail();
                $occurrence = RecurringOccurrence::query()->whereKey($candidate->occurrence_id)->lockForUpdate()->firstOrFail();
            }
            $transaction = Transaction::query()->whereKey($transaction->transaction_id)->lockForUpdate()->firstOrFail();
            if ($transaction->saving_goal_id !== null) {
                throw new TransactionConflict('Giao dịch hoàn thành mục tiêu không thể hủy riêng lẻ.');
            }
            if ($transaction->status === 'CANCELLED') {
                throw new TransactionConflict('Giao dịch đã được hủy.');
            }
            $transaction->update(['status' => 'CANCELLED']);
            $this->balances->assertNonNegativeTimeline($user->user_id);
            if ($occurrence !== null) {
                $occurrence->update(['status' => 'PENDING', 'suppression_reason' => null]);
            }
        });
    }

    private function createAfterLock(int $userId, array $data): Transaction
    {
        $this->validateReferences($userId, $data);
        $transaction = Transaction::query()->create([...$data, 'status' => 'COMPLETED']);
        $this->balances->assertNonNegativeTimeline($userId);

        return $transaction;
    }

    private function confirmationData(RecurringOccurrence $occurrence, array $overrides): array
    {
        $defaultDate = CarbonImmutable::parse(
            $occurrence->occurrence_date->toDateString().' 00:00:00',
            config('finmate.business_timezone'),
        )->utc()->toDateTimeString();

        return [
            'account_id' => $overrides['account_id'] ?? $occurrence->snapshot_account_id,
            'category_id' => $occurrence->snapshot_category_id,
            'schedule_id' => $occurrence->schedule_id,
            'recurring_occurrence_id' => $occurrence->occurrence_id,
            'transaction_type' => $occurrence->snapshot_type,
            'amount' => $overrides['amount'] ?? $occurrence->snapshot_amount,
            'transaction_date' => $overrides['transaction_date'] ?? $defaultDate,
            'note' => array_key_exists('note', $overrides) ? $overrides['note'] : null,
            'location' => null,
            'image' => null,
            'destination_account_id' => null,
        ];
    }

    private function sameConfirmation(Transaction $transaction, array $data): bool
    {
        return (int) $transaction->account_id === (int) $data['account_id']
            && (int) $transaction->category_id === (int) $data['category_id']
            && $transaction->transaction_type === $data['transaction_type']
            && bccomp((string) $transaction->amount, (string) $data['amount'], 2) === 0
            && $transaction->transaction_date->equalTo(CarbonImmutable::parse($data['transaction_date']))
            && $transaction->note === $data['note'];
    }

    private function validateReferences(int $userId, array $data): void
    {
        $source = $this->activeAccount($userId, (int) $data['account_id'], 'account_id');
        $type = $data['transaction_type'];
        if ($type === 'TRANSFER') {
            if (($data['category_id'] ?? null) !== null) {
                throw ValidationException::withMessages(['category_id' => ['TRANSFER không sử dụng category.']]);
            }
            $destinationId = $data['destination_account_id'] ?? null;
            if ($destinationId === null || (int) $destinationId === $source->account_id) {
                throw ValidationException::withMessages(['destination_account_id' => ['Tài khoản đích không hợp lệ.']]);
            }
            $this->activeAccount($userId, (int) $destinationId, 'destination_account_id');

            return;
        }

        if (($data['destination_account_id'] ?? null) !== null) {
            throw ValidationException::withMessages(['destination_account_id' => ['INCOME/EXPENSE không có tài khoản đích.']]);
        }
        $categoryId = $data['category_id'] ?? null;
        $category = $categoryId === null ? null : Category::query()->where('user_id', $userId)->whereKey($categoryId)->first();
        if ($category === null || $category->category_type !== $type) {
            throw ValidationException::withMessages(['category_id' => ['Category không thuộc user hoặc không đúng loại giao dịch.']]);
        }
        if (! $this->categoryAvailability->isAvailableForTransactions($category)) {
            throw ValidationException::withMessages(['category_id' => ['Category không khả dụng cho giao dịch mới.']]);
        }
    }

    private function activeAccount(int $userId, int $accountId, string $field): Account
    {
        $account = Account::query()->where('user_id', $userId)->whereKey($accountId)->first();
        if ($account === null || $account->status !== 'ACTIVE') {
            throw ValidationException::withMessages([$field => ['Tài khoản không thuộc user hoặc không ACTIVE.']]);
        }

        return $account;
    }
}
