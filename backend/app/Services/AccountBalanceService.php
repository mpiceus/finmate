<?php

namespace App\Services;

use App\Exceptions\TransactionConflict;
use App\Models\Account;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\DB;

class AccountBalanceService
{
    public function assertNonNegativeTimeline(int $userId): void
    {
        $balances = DB::table('accounts')->where('user_id', $userId)
            ->pluck('initial_balance', 'account_id')->map(fn ($value) => (string) $value)->all();

        $transactions = DB::table('transactions as t')
            ->join('accounts as a', 'a.account_id', '=', 't.account_id')
            ->where('a.user_id', $userId)->where('t.status', 'COMPLETED')
            ->orderBy('t.transaction_date')->orderBy('t.transaction_id')
            ->get(['t.transaction_type', 't.amount', 't.account_id', 't.destination_account_id']);

        foreach ($transactions as $transaction) {
            $source = (int) $transaction->account_id;
            $amount = (string) $transaction->amount;

            if ($transaction->transaction_type === 'INCOME') {
                $balances[$source] = bcadd($balances[$source], $amount, 2);
            } else {
                $balances[$source] = bcsub($balances[$source], $amount, 2);
            }

            if (bccomp($balances[$source], '0', 2) < 0) {
                throw new TransactionConflict('Giao dịch làm số dư tài khoản âm theo dòng thời gian.');
            }

            if ($transaction->transaction_type === 'TRANSFER') {
                $destination = (int) $transaction->destination_account_id;
                $balances[$destination] = bcadd($balances[$destination], $amount, 2);
            }
        }
    }

    /**
     * Attach the computed current_balance attribute to each account.
     *
     * @param  Collection<int, Account>  $accounts
     */
    public function attach(Collection $accounts): Collection
    {
        if ($accounts->isEmpty()) {
            return $accounts;
        }

        $balances = DB::table('accounts as a')
            ->leftJoin('transactions as t', function ($join): void {
                $join->on(function ($condition): void {
                    $condition->on('t.account_id', '=', 'a.account_id')
                        ->orOn('t.destination_account_id', '=', 'a.account_id');
                })->where('t.status', '=', 'COMPLETED')
                    ->where('t.transaction_date', '<=', now());
            })
            ->whereIn('a.account_id', $accounts->modelKeys())
            ->groupBy('a.account_id', 'a.initial_balance')
            ->selectRaw("a.account_id, (a.initial_balance + COALESCE(SUM(CASE
                WHEN t.transaction_type = 'INCOME' AND t.account_id = a.account_id THEN t.amount
                WHEN t.transaction_type = 'EXPENSE' AND t.account_id = a.account_id THEN -t.amount
                WHEN t.transaction_type = 'TRANSFER' AND t.account_id = a.account_id THEN -t.amount
                WHEN t.transaction_type = 'TRANSFER' AND t.destination_account_id = a.account_id THEN t.amount
                ELSE 0 END), 0))::numeric(15,2) AS current_balance")
            ->pluck('current_balance', 'account_id');

        return $accounts->each(function (Account $account) use ($balances): void {
            $account->setAttribute('current_balance', (string) $balances[$account->account_id]);
        });
    }

    public function attachOne(Account $account): Account
    {
        return $this->attach(new Collection([$account]))->first();
    }

    /**
     * @return array<string, int|string>
     */
    public function summary(int $userId): array
    {
        $row = DB::selectOne("WITH account_balances AS (
            SELECT a.account_id, a.account_type, a.status,
                (a.initial_balance + COALESCE(SUM(CASE
                    WHEN t.transaction_type = 'INCOME' AND t.account_id = a.account_id THEN t.amount
                    WHEN t.transaction_type = 'EXPENSE' AND t.account_id = a.account_id THEN -t.amount
                    WHEN t.transaction_type = 'TRANSFER' AND t.account_id = a.account_id THEN -t.amount
                    WHEN t.transaction_type = 'TRANSFER' AND t.destination_account_id = a.account_id THEN t.amount
                    ELSE 0 END), 0))::numeric(15,2) AS balance
            FROM accounts a
            LEFT JOIN transactions t
              ON (t.account_id = a.account_id OR t.destination_account_id = a.account_id)
             AND t.status = 'COMPLETED'
             AND t.transaction_date <= CURRENT_TIMESTAMP
            WHERE a.user_id = ?
            GROUP BY a.account_id, a.account_type, a.status, a.initial_balance
        )
        SELECT
            COALESCE(SUM(balance) FILTER (WHERE status = 'ACTIVE'), 0)::numeric(15,2) AS active_total_balance,
            COALESCE(SUM(balance), 0)::numeric(15,2) AS all_total_balance,
            COALESCE(SUM(balance) FILTER (WHERE status = 'ACTIVE' AND account_type = 'CASH'), 0)::numeric(15,2) AS cash_balance,
            COALESCE(SUM(balance) FILTER (WHERE status = 'ACTIVE' AND account_type IN ('REGULAR', 'SAVINGS')), 0)::numeric(15,2) AS bank_balance,
            COUNT(*) FILTER (WHERE status = 'ACTIVE') AS accounts_count,
            COUNT(*) AS all_accounts_count
        FROM account_balances", [$userId]);

        return [
            'total_balance' => (string) $row->active_total_balance,
            'active_total_balance' => (string) $row->active_total_balance,
            'all_total_balance' => (string) $row->all_total_balance,
            'cash_balance' => (string) $row->cash_balance,
            'bank_balance' => (string) $row->bank_balance,
            'accounts_count' => (int) $row->accounts_count,
            'all_accounts_count' => (int) $row->all_accounts_count,
        ];
    }
}
