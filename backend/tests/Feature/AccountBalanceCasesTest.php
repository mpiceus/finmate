<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class AccountBalanceCasesTest extends TestCase
{
    use DatabaseTransactions;

    private function account(User $user, string $number, string $balance, string $status = 'ACTIVE'): Account
    {
        return Account::query()->create([
            'user_id' => $user->user_id,
            'account_name' => 'Account '.$number,
            'account_type' => 'REGULAR',
            'bank_name' => 'BIDV',
            'bank_account_number' => $number,
            'initial_balance' => $balance,
            'status' => $status,
        ]);
    }

    private function checkBalance(array $transactions, string $expectedA, string $expectedB = '500.00', string $active = '1500.00', string $all = '1500.00', string $initial = '1000.00', bool $inactive = false, bool $foreign = false): void
    {
        $this->freezeTime();
        $user = User::factory()->create();
        $token = $user->createToken('test')->plainTextToken;
        $a = $this->account($user, '001', $initial);
        $b = $this->account($user, '002', '500.00', $inactive ? 'INACTIVE' : 'ACTIVE');
        if ($foreign) {
            $this->account(User::factory()->create(), '003', '5000.00');
        }
        foreach ($transactions as [$type, $amount, $status, $future]) {
            DB::table('transactions')->insert([
                'account_id' => $a->account_id,
                'category_id' => null,
                'schedule_id' => null,
                'transaction_type' => $type,
                'amount' => $amount,
                'transaction_date' => $future ? now()->addDay() : now()->subMinute(),
                'destination_account_id' => $type === 'TRANSFER' ? $b->account_id : null,
                'status' => $status,
            ]);
        }
        if (in_array($initial, ['0.30', '100.00'], true)) {
            app(\App\Services\AccountBalanceService::class)->assertNonNegativeTimeline($user->user_id);
        }
        $before = DB::table('transactions')->orderBy('transaction_id')->get()->toArray();
        foreach ([[$a, $expectedA], [$b, $expectedB]] as [$account, $expected]) {
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->getJson('/api/v1/accounts/'.$account->account_id)
                ->assertOk()->assertJsonPath('data.account.current_balance', $expected);
        }
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/accounts')
            ->assertOk()->assertJsonFragment(['account_id' => $a->account_id, 'current_balance' => $expectedA])
            ->assertJsonFragment(['account_id' => $b->account_id, 'current_balance' => $expectedB]);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/accounts/summary')->assertOk()
            ->assertJsonPath('data.active_total_balance', $active)
            ->assertJsonPath('data.all_total_balance', $all);
        $this->assertSame($initial, $a->fresh()->initial_balance);
        $this->assertSame('500.00', $b->fresh()->initial_balance);
        $this->assertEquals($before, DB::table('transactions')->orderBy('transaction_id')->get()->toArray());
    }

    public function test_tc_it_acc_047(): void
    {
        $this->checkBalance([], '1000.00');
    }

    public function test_tc_it_acc_048(): void
    {
        $this->checkBalance([['INCOME', '200.00', 'COMPLETED', false]], '1200.00', '500.00', '1700.00', '1700.00');
    }

    public function test_tc_it_acc_049(): void
    {
        $this->checkBalance([['EXPENSE', '200.00', 'COMPLETED', false]], '800.00', '500.00', '1300.00', '1300.00');
    }

    public function test_tc_it_acc_050(): void
    {
        $this->checkBalance([['TRANSFER', '200.00', 'COMPLETED', false]], '800.00', '700.00');
    }

    public function test_tc_it_acc_051(): void
    {
        $this->checkBalance([['INCOME', '200.00', 'COMPLETED', true]], '1000.00');
    }

    public function test_tc_it_acc_052(): void
    {
        $this->checkBalance([['EXPENSE', '200.00', 'COMPLETED', true]], '1000.00');
    }

    public function test_tc_it_acc_053(): void
    {
        $this->checkBalance([['INCOME', '200.00', 'CANCELLED', false]], '1000.00');
    }

    public function test_tc_it_acc_054(): void
    {
        $this->checkBalance([['EXPENSE', '200.00', 'CANCELLED', false]], '1000.00');
    }

    public function test_tc_it_acc_055(): void
    {
        $this->checkBalance([['TRANSFER', '200.00', 'CANCELLED', false]], '1000.00');
    }

    public function test_tc_it_acc_056(): void
    {
        $this->checkBalance([], '1000.00');
    }

    public function test_tc_it_acc_057(): void
    {
        $this->checkBalance([], '1000.00', foreign: true);
    }

    public function test_tc_it_acc_058(): void
    {
        $this->checkBalance([], '1000.00', active: '1000.00', inactive: true);
    }

    public function test_tc_it_acc_059(): void
    {
        $this->checkBalance([
            ['EXPENSE', '0.10', 'COMPLETED', false],
            ['EXPENSE', '0.20', 'COMPLETED', false],
        ], '0.00', active: '500.00', all: '500.00', initial: '0.30');
    }

    public function test_tc_it_acc_060(): void
    {
        $this->checkBalance(array_fill(0, 100, ['EXPENSE', '0.01', 'COMPLETED', false]),
            '99.00', active: '599.00', all: '599.00', initial: '100.00');
    }

    public function test_tc_it_acc_156(): void
    {
        $dbTime = DB::selectOne('SELECT CURRENT_TIMESTAMP AS test_time')->test_time;
        $this->travelTo(\Illuminate\Support\Carbon::parse($dbTime)->setTimezone(config('app.timezone'))->startOfSecond());
        $user = User::factory()->create();
        $token = $user->createToken('test')->plainTextToken;
        $a = $this->account($user, '001', '1000.00');
        foreach ([[-1, '10.00'], [0, '20.00'], [1, '40.00']] as [$offset, $amount]) {
            DB::table('transactions')->insert([
                'account_id' => $a->account_id, 'category_id' => null, 'schedule_id' => null,
                'transaction_type' => 'INCOME', 'amount' => $amount,
                'transaction_date' => now()->addSeconds($offset),
                'destination_account_id' => null, 'status' => 'COMPLETED',
            ]);
        }
        $this->withToken($token)->getJson('/api/v1/accounts/'.$a->account_id)
            ->assertOk()->assertJsonPath('data.account.current_balance', '1030.00');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/accounts/summary')
            ->assertOk()->assertJsonPath('data.active_total_balance', '1030.00')
            ->assertJsonPath('data.all_total_balance', '1030.00');
        $this->assertSame('1000.00', $a->fresh()->initial_balance);
    }

    public function test_tc_it_acc_157(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->plainTextToken;
        $a = $this->account($user, '001', '6000000000000.00');
        $b = $this->account($user, '002', '6000000000000.00');
        DB::beginTransaction();
        try {
            $response = $this->withToken($token)->getJson('/api/v1/accounts/summary');
        } finally {
            DB::rollBack();
        }
        if ($response->status() === 500) {
            DB::beginTransaction();
            try {
                app(\App\Services\AccountBalanceService::class)->summary($user->user_id);
            } catch (\Illuminate\Database\QueryException $e) {
                fwrite(STDERR, "\nTC-IT-ACC-157 SQLSTATE ".$e->getCode()."\n");
            } finally {
                DB::rollBack();
            }
        }
        fwrite(STDERR, "\nTC-IT-ACC-157 summary HTTP ".$response->status()." totals ".json_encode([
            'active' => $response->json('data.active_total_balance'),
            'all' => $response->json('data.all_total_balance'),
        ])."\n");
        $this->assertSame('6000000000000.00', $a->fresh()->initial_balance);
        $this->assertSame('6000000000000.00', $b->fresh()->initial_balance);
        $response->assertOk()->assertJsonPath('data.active_total_balance', '12000000000000.00')
            ->assertJsonPath('data.all_total_balance', '12000000000000.00');
    }
}
