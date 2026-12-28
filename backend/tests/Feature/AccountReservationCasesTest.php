<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\Category;
use App\Models\GoalContribution;
use App\Models\RecurringSchedule;
use App\Models\RecurringOccurrence;
use App\Models\Transaction;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

class AccountReservationCasesTest extends TestCase
{
    use DatabaseTransactions;

    private function fixture(): array
    {
        $user = User::factory()->create();
        $account = Account::query()->create(['user_id' => $user->user_id, 'account_name' => 'Account', 'account_type' => 'REGULAR', 'bank_name' => 'Bank', 'bank_account_number' => '001', 'initial_balance' => '1000.00', 'status' => 'ACTIVE']);
        return [$user, $user->createToken('test')->plainTextToken, $account];
    }

    private function goal(string $token): int
    {
        $this->app['auth']->forgetGuards();
        return $this->withToken($token)->postJson('/api/v1/saving-goals', ['name' => 'Laptop', 'target_amount' => '1000.00', 'start_date' => now()->toDateString(), 'deadline' => null])->assertCreated()->json('data.goal.goal_id');
    }

    public function test_tc_it_acc_104(): void
    {
        [$user, $token, $account] = $this->fixture();
        $category = Category::query()->create(['user_id' => $user->user_id, 'category_name' => 'Rent', 'category_type' => 'EXPENSE', 'status' => 'ACTIVE']);
        $account->update(['status' => 'INACTIVE']);
        $before = RecurringSchedule::query()->count();
        $occurrences = RecurringOccurrence::query()->count();
        $payload = ['account_id' => $account->account_id, 'category_id' => $category->category_id, 'name' => 'Rent', 'transaction_type' => 'EXPENSE', 'amount' => '50.00', 'frequency' => 'MONTHLY', 'start_date' => now()->addDays(2)->toDateString()];
        $response = $this->withToken($token)->postJson('/api/v1/recurring-schedules', $payload);
        $this->assertContains($response->status(), [409, 422]);
        $this->assertSame($before, RecurringSchedule::query()->count());
        $this->assertSame($occurrences, RecurringOccurrence::query()->count());
        $account->update(['status' => 'ACTIVE']);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson('/api/v1/recurring-schedules', $payload)->assertCreated();
    }

    public function test_tc_it_acc_105(): void
    {
        [, $token, $account] = $this->fixture();
        $goal = $this->goal($token);
        $account->update(['status' => 'INACTIVE']);
        $before = GoalContribution::query()->count();
        $this->app['auth']->forgetGuards();
        $response = $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/contributions", ['account_id' => $account->account_id, 'amount' => '100.00']);
        $this->assertContains($response->status(), [409, 422]);
        $this->assertSame($before, GoalContribution::query()->count());
        $account->update(['status' => 'ACTIVE']);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/contributions", ['account_id' => $account->account_id, 'amount' => '100.00'])->assertCreated();
    }

    public function test_tc_it_acc_155(): void
    {
        [, $token, $account] = $this->fixture();
        $goal = $this->goal($token);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/contributions", ['account_id' => $account->account_id, 'amount' => '800.00'])->assertCreated();
        $this->assertSame(0, Transaction::query()->where('account_id', $account->account_id)->count());
        $before = GoalContribution::query()->where('goal_id', $goal)->get()->toArray();
        $this->app['auth']->forgetGuards();
        $response = $this->withToken($token)->patchJson('/api/v1/accounts/'.$account->account_id, ['initial_balance' => '500.00']);
        fwrite(STDERR, "\nTC-IT-ACC-155 PATCH HTTP ".$response->status()."\n");
        $this->assertSame($before, GoalContribution::query()->where('goal_id', $goal)->get()->toArray());
        if ($response->status() === 200) {
            $this->assertSame('500.00', $account->fresh()->initial_balance);
            $this->app['auth']->forgetGuards();
            $rows = $this->withToken($token)->getJson('/api/v1/saving-goals/reservations')->assertOk()->json('data.accounts');
            $row = collect($rows)->firstWhere('account_id', $account->account_id);
            $this->assertNotNull($row);
            fwrite(STDERR, "\nTC-IT-ACC-155 reservation ".json_encode($row)."\n");
            $this->assertSame('800.00', $row['reserved_balance']);
            $this->assertSame('-300.00', $row['available_balance']);
            $this->assertSame('300.00', $row['reservation_shortfall']);
        } else {
            $this->assertContains($response->status(), [409, 422]);
            $this->assertSame('1000.00', $account->fresh()->initial_balance);
        }
    }
}
