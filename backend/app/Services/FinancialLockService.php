<?php

namespace App\Services;

use App\Models\Account;
use Illuminate\Support\Facades\DB;

class FinancialLockService
{
    public function lockUser(int $userId): void
    {
        DB::select('SELECT pg_advisory_xact_lock(?)', [$userId]);
    }

    public function lockUserAndAccounts(int $userId): void
    {
        $this->lockUser($userId);
        Account::query()->where('user_id', $userId)->orderBy('account_id')->lockForUpdate()->get();
    }
}
