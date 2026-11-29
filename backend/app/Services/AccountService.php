<?php

namespace App\Services;

use App\Exceptions\AccountConflict;
use App\Models\Account;
use App\Models\User;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class AccountService
{
    public function create(User $user, array $data): Account
    {
        if ($data['account_type'] === 'CASH') {
            throw new AccountConflict('Mỗi người dùng chỉ có một tài khoản CASH được tạo tự động.');
        }

        return DB::transaction(function () use ($user, $data): Account {
            $this->lockUser($user->user_id);
            $this->ensureBankIdentityAvailable($user->user_id, $data['bank_name'], $data['bank_account_number']);

            return Account::query()->create([
                ...Arr::only($data, ['account_name', 'account_type', 'bank_name', 'bank_account_number', 'initial_balance']),
                'user_id' => $user->user_id,
                'initial_balance' => $data['initial_balance'] ?? 0,
                'status' => 'ACTIVE',
            ]);
        });
    }

    public function update(Account $account, array $data): Account
    {
        return DB::transaction(function () use ($account, $data): Account {
            $this->lockUser($account->user_id);
            $account->refresh();

            if (($data['status'] ?? null) === 'INACTIVE' && $account->account_type === 'CASH') {
                throw new AccountConflict('Tài khoản CASH không thể chuyển sang INACTIVE.');
            }

            if ($account->account_type === 'CASH'
                && (array_key_exists('bank_name', $data) || array_key_exists('bank_account_number', $data))) {
                throw ValidationException::withMessages([
                    'bank_name' => ['Tài khoản CASH không có thông tin ngân hàng.'],
                    'bank_account_number' => ['Tài khoản CASH không có thông tin ngân hàng.'],
                ]);
            }

            if (array_key_exists('initial_balance', $data)
                && bccomp((string) $data['initial_balance'], (string) $account->initial_balance, 2) !== 0
                && $this->hasAnyTransaction($account->account_id)) {
                throw new AccountConflict('Không thể sửa số dư ban đầu của tài khoản đã phát sinh giao dịch.');
            }

            if ($account->account_type !== 'CASH') {
                $bankName = $data['bank_name'] ?? $account->bank_name;
                $bankAccountNumber = $data['bank_account_number'] ?? $account->bank_account_number;
                if ($bankName === null || $bankName === '' || $bankAccountNumber === null || $bankAccountNumber === '') {
                    throw ValidationException::withMessages([
                        'bank_name' => ['Tên ngân hàng và số tài khoản là bắt buộc.'],
                        'bank_account_number' => ['Tên ngân hàng và số tài khoản là bắt buộc.'],
                    ]);
                }
                $this->ensureBankIdentityAvailable($account->user_id, $bankName, $bankAccountNumber, $account->account_id);
            }

            $account->update(Arr::only($data, [
                'account_name',
                'bank_name',
                'bank_account_number',
                'initial_balance',
                'status',
            ]));

            return $account->fresh();
        });
    }

    private function hasAnyTransaction(int $accountId): bool
    {
        return DB::table('transactions')
            ->where('account_id', $accountId)
            ->orWhere('destination_account_id', $accountId)
            ->exists();
    }

    private function ensureBankIdentityAvailable(int $userId, string $bankName, string $bankAccountNumber, ?int $exceptId = null): void
    {
        $query = Account::query()
            ->where('user_id', $userId)
            ->whereRaw('LOWER(bank_name) = LOWER(?)', [$bankName])
            ->where('bank_account_number', $bankAccountNumber);

        if ($exceptId !== null) {
            $query->whereKeyNot($exceptId);
        }

        if ($query->exists()) {
            throw new AccountConflict('Tài khoản ngân hàng này đã tồn tại.');
        }
    }

    private function lockUser(int $userId): void
    {
        DB::select('SELECT pg_advisory_xact_lock(?)', [$userId]);
    }
}
