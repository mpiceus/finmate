<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\Category;
use App\Models\RecurringSchedule;
use App\Models\RecurringOccurrence;
use App\Models\Transaction;
use App\Models\User;
use App\Services\AccountBalanceService;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\DB;
use PHPUnit\Framework\Attributes\DataProvider;
use Symfony\Component\Process\Process;
use Tests\TestCase;

class RecurringConcurrencyTest extends TestCase
{
    #[DataProvider('raceCases')]
    public function test_rec_race(string $left, string $right): void
    {
        $this->assertSame('pgsql', DB::connection()->getDriverName());
        $this->assertSame(0, DB::transactionLevel());
        $user = User::factory()->create();
        $dir = sys_get_temp_dir().'/rec-race-'.bin2hex(random_bytes(8));
        mkdir($dir, 0700);
        $workers = [];
        try {
            $account = Account::query()->create(['user_id' => $user->user_id, 'account_name' => 'REC race', 'account_type' => 'REGULAR', 'bank_name' => 'Bank', 'bank_account_number' => fake()->unique()->numerify('########'), 'initial_balance' => '1000000', 'status' => 'ACTIVE']);
            $category = Category::query()->create(['user_id' => $user->user_id, 'category_name' => 'REC race', 'category_type' => 'EXPENSE', 'status' => 'ACTIVE']);
            $schedule = RecurringSchedule::query()->create(['account_id' => $account->account_id, 'category_id' => $category->category_id, 'name' => 'REC race', 'transaction_type' => 'EXPENSE', 'amount' => '100000', 'frequency' => 'DAILY', 'start_date' => '2026-11-15', 'next_occurrence' => '2026-11-15', 'status' => 'ACTIVE', 'revision' => 1]);
            $occurrence = null;
            if (str_contains($left, 'confirm') || $left === 'skip') {
                app(\App\Services\OccurrenceMaterializationService::class)->materializeForUser($user->user_id, CarbonImmutable::parse('2026-11-15', config('finmate.business_timezone')));
                $occurrence = RecurringOccurrence::query()->where('schedule_id', $schedule->schedule_id)->value('occurrence_id');
            }
            $token = $user->createToken('race')->plainTextToken;
            $config = config('database.connections.pgsql');
            $env = ['APP_ENV' => 'testing', 'DB_CONNECTION' => 'pgsql', 'DB_HOST' => (string) $config['host'], 'DB_PORT' => (string) $config['port'], 'DB_DATABASE' => (string) $config['database'], 'DB_USERNAME' => (string) $config['username'], 'DB_PASSWORD' => (string) $config['password'], 'DB_URL' => '', 'DB_SSLMODE' => 'disable'];
            foreach ([$left, $right] as $i => $action) {
                $worker = new Process([PHP_BINARY, base_path('tests/Support/rec-race-worker.php'), $dir, (string) $i, $action, (string) $user->user_id, (string) $schedule->schedule_id, (string) ($occurrence ?? 0)], base_path(), [...$env, 'REC_RACE_TOKEN' => $token]);
                $worker->setTimeout(30);
                $worker->start();
                $workers[] = $worker;
            }
            $deadline = microtime(true) + 15;
            while (! is_file($dir.'/ready-0') || ! is_file($dir.'/ready-1')) {
                if (microtime(true) > $deadline || ! $workers[0]->isRunning() || ! $workers[1]->isRunning()) {
                    $this->fail('Workers did not reach barrier: '.$workers[0]->getErrorOutput().$workers[1]->getErrorOutput());
                }
                usleep(10000);
            }
            $this->assertNotSame(file_get_contents($dir.'/ready-0'), file_get_contents($dir.'/ready-1'));
            touch($dir.'/go');
            $results = [];
            foreach ($workers as $worker) {
                $worker->wait();
                $this->assertTrue($worker->isSuccessful(), $worker->getErrorOutput());
                $results[] = json_decode($worker->getOutput(), true, 512, JSON_THROW_ON_ERROR);
            }
            $statuses = array_column($results, 'status');
            sort($statuses);
            $rows = RecurringOccurrence::query()->where('schedule_id', $schedule->schedule_id)->get();
            $this->assertSame($rows->count(), $rows->pluck('occurrence_date')->map(fn ($d) => $d->toDateString())->unique()->count());
            $transactions = Transaction::query()->where('schedule_id', $schedule->schedule_id)->where('status', 'COMPLETED')->get();
            if ($left === 'materialize') {
                $this->assertSame([200, 200], $statuses);
                $this->assertSame(['2026-11-15', '2026-11-16'], $rows->sortBy('occurrence_date')->map(fn ($r) => $r->occurrence_date->toDateString())->values()->all());
                $this->assertCount(0, $transactions);
            } elseif ($left === 'pause') {
                $this->assertSame([200, 200], $statuses);
                $this->assertSame('PAUSED', $schedule->fresh()->status);
                $this->assertCount(0, $rows->filter(fn ($r) => $r->status === 'PENDING' && $r->occurrence_date->toDateString() > '2026-11-15'));
                $this->assertCount(0, $transactions);
            } elseif ($left === 'skip') {
                $this->assertContains($statuses, [[200, 409], [201, 409]]);
                $state = RecurringOccurrence::query()->findOrFail($occurrence)->status;
                $this->assertSame($statuses[0] === 200 ? 'SKIPPED' : 'CONFIRMED', $state);
                $this->assertCount($state === 'SKIPPED' ? 0 : 1, $transactions);
            } else {
                $this->assertSame($right === 'confirm200' ? [201, 409] : [200, 201], $statuses);
                $this->assertCount(1, $transactions);
                if ($right !== 'confirm200') {
                    $this->assertSame($results[0]['transaction_id'], $results[1]['transaction_id']);
                }
            }
            $expected = 1000000 - $transactions->sum('amount');
            // All confirmed fixtures are dated on the frozen business day.
            CarbonImmutable::setTestNow(CarbonImmutable::parse('2026-11-15 12:00:00', config('finmate.business_timezone')));
            $this->assertEquals($expected, app(AccountBalanceService::class)->attachOne($account->fresh())->current_balance);
        } finally {
            foreach ($workers as $worker) {
                $worker->stop(1);
            }
            CarbonImmutable::setTestNow();
            DB::transaction(function () use ($user): void {
                $accounts = Account::query()->where('user_id', $user->user_id)->pluck('account_id');
                $schedules = RecurringSchedule::query()->whereIn('account_id', $accounts)->pluck('schedule_id');
                Transaction::query()->whereIn('account_id', $accounts)->delete();
                DB::table('recurring_schedule_pauses')->whereIn('schedule_id', $schedules)->delete();
                RecurringOccurrence::query()->whereIn('schedule_id', $schedules)->delete();
                RecurringSchedule::query()->whereIn('schedule_id', $schedules)->delete();
                $user->tokens()->delete();
                Account::query()->whereIn('account_id', $accounts)->delete();
                Category::query()->where('user_id', $user->user_id)->delete();
                $user->delete();
            });
            foreach (glob($dir.'/*') as $file) {
                unlink($file);
            }
            rmdir($dir);
        }
    }


    #[DataProvider('forecastRaceCases')]
    public function test_rec_forecast_race(string $scenario, string $type, string $date, string $expected): void
    {
        $this->assertSame('pgsql', DB::connection()->getDriverName());
        $this->assertSame(0, DB::transactionLevel());
        CarbonImmutable::setTestNow(CarbonImmutable::parse('2026-11-15 12:00:00', config('finmate.business_timezone')));
        $user = User::factory()->create();
        $dir = sys_get_temp_dir().'/rec-forecast-'.bin2hex(random_bytes(8));
        mkdir($dir, 0700);
        $worker = null;
        try {
            $account = Account::query()->create(['user_id' => $user->user_id, 'account_name' => 'Forecast race', 'account_type' => 'REGULAR', 'bank_name' => 'Bank', 'bank_account_number' => fake()->unique()->numerify('########'), 'initial_balance' => '1000000', 'status' => 'ACTIVE']);
            $category = Category::query()->create(['user_id' => $user->user_id, 'category_name' => 'Forecast race', 'category_type' => $type, 'status' => 'ACTIVE']);
            $schedule = RecurringSchedule::query()->create(['account_id' => $account->account_id, 'category_id' => $category->category_id, 'name' => 'Forecast race', 'transaction_type' => $type, 'amount' => '100000', 'frequency' => 'DAILY', 'start_date' => $date, 'end_date' => $date, 'next_occurrence' => $date, 'status' => 'ACTIVE', 'revision' => 1]);
            app(\App\Services\OccurrenceMaterializationService::class)->materializeForUser($user->user_id, CarbonImmutable::parse($date, config('finmate.business_timezone')));
            $occ = RecurringOccurrence::query()->where('schedule_id', $schedule->schedule_id)->firstOrFail();
            $service = app(\App\Services\TransactionService::class);
            $transaction = $scenario === 'cancel' ? $service->confirmOccurrence($user, $occ->occurrence_id, [])['transaction'] : null;
            $config = config('database.connections.pgsql');
            $env = ['APP_ENV' => 'testing', 'DB_CONNECTION' => 'pgsql', 'DB_HOST' => (string) $config['host'], 'DB_PORT' => (string) $config['port'], 'DB_DATABASE' => (string) $config['database'], 'DB_USERNAME' => (string) $config['username'], 'DB_PASSWORD' => (string) $config['password'], 'DB_URL' => '', 'DB_SSLMODE' => 'disable'];
            $worker = new Process([PHP_BINARY, base_path('tests/Support/rec-race-worker.php'), $dir, '0', $scenario === 'actual' ? 'forecastActual' : 'forecastBalance', (string) $user->user_id, (string) $schedule->schedule_id, (string) $occ->occurrence_id], base_path(), $env);
            $worker->setTimeout(40);
            $worker->start();
            $wait = function (string $file) use ($dir, $worker): void {
                $deadline = microtime(true) + 15;
                while (! is_file($dir.'/'.$file)) {
                    if (microtime(true) > $deadline || ! $worker->isRunning()) {
                        $this->fail('Forecast barrier not reached: '.$file.' '.$worker->getErrorOutput());
                    }
                    usleep(10000);
                }
            };
            $wait('ready-0');
            $this->assertNotSame((string) DB::selectOne('select pg_backend_pid() as pid')->pid, file_get_contents($dir.'/ready-0'));
            touch($dir.'/go');
            $wait('forecast-read');
            if ($scenario === 'cancel') {
                $service->cancel($user, $transaction);
            } else {
                $service->confirmOccurrence($user, $occ->occurrence_id, []);
            }
            touch($dir.'/mutation-done');
            $worker->wait();
            $this->assertTrue($worker->isSuccessful(), $worker->getErrorOutput());
            $data = json_decode($worker->getOutput(), true, 512, JSON_THROW_ON_ERROR);
            fwrite(STDERR, 'REC forecast race '.json_encode($data).PHP_EOL);
            $this->assertEquals($expected, $data['accounts'][0]['projected_balance']);
            $this->assertLessThanOrEqual(1, count($data['events']));
        } finally {
            if ($worker !== null) { $worker->stop(1); }
            CarbonImmutable::setTestNow();
            DB::transaction(function () use ($user): void {
                $accounts = Account::query()->where('user_id', $user->user_id)->pluck('account_id');
                $schedules = RecurringSchedule::query()->whereIn('account_id', $accounts)->pluck('schedule_id');
                Transaction::query()->whereIn('account_id', $accounts)->delete();
                DB::table('recurring_schedule_pauses')->whereIn('schedule_id', $schedules)->delete();
                RecurringOccurrence::query()->whereIn('schedule_id', $schedules)->delete();
                RecurringSchedule::query()->whereIn('schedule_id', $schedules)->delete();
                Account::query()->whereIn('account_id', $accounts)->delete();
                Category::query()->where('user_id', $user->user_id)->delete();
                $user->delete();
            });
            foreach (glob($dir.'/*') as $file) { unlink($file); }
            rmdir($dir);
        }
    }

    public static function forecastRaceCases(): array
    {
        return [
            'TC-IT-REC-761' => ['balance', 'EXPENSE', '2026-11-15', '900000.00'],
            'TC-IT-REC-762' => ['balance', 'INCOME', '2026-11-15', '1100000.00'],
            'TC-IT-REC-763' => ['actual', 'EXPENSE', '2026-11-16', '900000.00'],
            'TC-IT-REC-764' => ['cancel', 'EXPENSE', '2026-11-15', '900000.00'],
        ];
    }

    public static function raceCases(): array
    {
        return [
            'TC-IT-REC-121' => ['materialize', 'materialize'],
            'TC-IT-REC-122' => ['materialize', 'apiMaterialize'],
            'TC-IT-REC-239' => ['confirm100', 'confirm100'],
            'TC-IT-REC-240' => ['confirm100', 'confirm200'],
            'TC-IT-REC-302' => ['skip', 'confirm100'],
            'TC-IT-REC-482' => ['pause', 'materialize30'],
        ];
    }
}
