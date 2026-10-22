<?php

namespace App\Services;

use App\Exceptions\TransactionConflict;
use App\Models\Account;
use App\Models\Category;
use App\Models\Transaction;
use App\Models\User;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class TransactionService
{
    public function __construct(
        private readonly AccountBalanceService $balances,
        private readonly CategoryAvailabilityService $categoryAvailability,
    ) {}

    public function create(User $user, array $data): Transaction
    {
        return DB::transaction(function () use ($user, $data): Transaction {
            $this->lockUserAndAccounts($user->user_id);
            $this->validateReferences($user->user_id, $data);
            $transaction = Transaction::query()->create([...$data, 'status' => 'COMPLETED']);
            $this->balances->assertNonNegativeTimeline($user->user_id);

            return $transaction;
        });
    }

    public function update(User $user, Transaction $transaction, array $data): Transaction
    {
        return DB::transaction(function () use ($user, $transaction, $data): Transaction {
            $this->lockUserAndAccounts($user->user_id);
            $transaction->refresh();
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
            $this->lockUserAndAccounts($user->user_id);
            $transaction->refresh();
            if ($transaction->status === 'CANCELLED') {
                throw new TransactionConflict('Giao dịch đã được hủy.');
            }
            $transaction->update(['status' => 'CANCELLED']);
            $this->balances->assertNonNegativeTimeline($user->user_id);
        });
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
        $category = $categoryId === null ? null : Category::query()
            ->where('user_id', $userId)->whereKey($categoryId)->first();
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

    private function lockUserAndAccounts(int $userId): void
    {
        DB::select('SELECT pg_advisory_xact_lock(?)', [$userId]);
        Account::query()->where('user_id', $userId)->orderBy('account_id')->lockForUpdate()->get();
    }
}
