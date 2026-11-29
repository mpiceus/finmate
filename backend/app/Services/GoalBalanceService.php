<?php

namespace App\Services;

use App\Models\Account;
use App\Models\GoalContribution;
use App\Models\SavingGoal;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

class GoalBalanceService
{
    public function __construct(private readonly AccountBalanceService $balances) {}

    public function savedAmount(SavingGoal $goal): string
    {
        return (string) (DB::table('goal_contributions')->where('goal_id', $goal->goal_id)
            ->selectRaw("COALESCE(SUM(CASE WHEN entry_type = 'CONTRIBUTION' THEN amount ELSE -amount END), 0)::numeric(15,2) AS net_amount")
            ->value('net_amount') ?? '0.00');
    }

    public function reservedForAccount(int $accountId): string
    {
        return (string) (DB::table('goal_contributions')->where('account_id', $accountId)
            ->selectRaw("COALESCE(SUM(CASE WHEN entry_type = 'CONTRIBUTION' THEN amount ELSE -amount END), 0)::numeric(15,2) AS net_amount")
            ->value('net_amount') ?? '0.00');
    }

    /** @return array<string, string|int> */
    public function accountSummary(Account $account): array
    {
        $this->balances->attachOne($account);
        $current = (string) $account->current_balance;
        $reserved = $this->reservedForAccount($account->account_id);
        $available = bcsub($current, $reserved, 2);

        return [
            'account_id' => $account->account_id,
            'current_balance' => $current,
            'reserved_balance' => $reserved,
            'available_balance' => $available,
            'reservation_shortfall' => bccomp($available, '0', 2) < 0 ? bcsub('0', $available, 2) : '0.00',
        ];
    }

    /** @return Collection<int, array<string, string|int>> */
    public function userAccountSummaries(int $userId): Collection
    {
        $accounts = Account::query()->where('user_id', $userId)->orderBy('account_id')->get();
        $this->balances->attach($accounts);
        $reserved = DB::table('goal_contributions')->whereIn('account_id', $accounts->modelKeys())
            ->groupBy('account_id')
            ->selectRaw("account_id, COALESCE(SUM(CASE WHEN entry_type = 'CONTRIBUTION' THEN amount ELSE -amount END), 0)::numeric(15,2) AS reserved")
            ->pluck('reserved', 'account_id');

        return $accounts->map(function (Account $account) use ($reserved): array {
            $current = (string) $account->current_balance;
            $amount = (string) ($reserved[$account->account_id] ?? '0.00');
            $available = bcsub($current, $amount, 2);

            return [
                'account_id' => $account->account_id,
                'current_balance' => $current,
                'reserved_balance' => $amount,
                'available_balance' => $available,
                'reservation_shortfall' => bccomp($available, '0', 2) < 0 ? bcsub('0', $available, 2) : '0.00',
            ];
        });
    }

    /** @return Collection<int, array<string, string|int>> */
    public function shortfalls(int $userId): Collection
    {
        return $this->userAccountSummaries($userId)->filter(fn ($row) => bccomp((string) $row['reservation_shortfall'], '0', 2) > 0)->values();
    }

    public function remainingForContribution(GoalContribution $contribution): string
    {
        $released = (string) GoalContribution::query()->where('source_contribution_id', $contribution->contribution_id)
            ->where('entry_type', 'RELEASE')->sum('amount');

        return bcsub((string) $contribution->amount, $released, 2);
    }
}
