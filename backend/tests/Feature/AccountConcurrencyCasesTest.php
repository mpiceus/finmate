<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Symfony\Component\Process\Process;
use Tests\TestCase;

class AccountConcurrencyCasesTest extends TestCase
{
    public function test_tc_it_acc_030(): void
    {
        $this->assertSame('finmate_auth_test', DB::connection()->getDatabaseName());
        $this->assertSame(0, DB::transactionLevel());
        $user = User::factory()->create();
        $token = $user->createToken('concurrency-test')->plainTextToken;
        $dir = sys_get_temp_dir().'/acc-race-'.bin2hex(random_bytes(8));
        mkdir($dir, 0700);
        $workers = [];
        $payload = ['account_name' => 'Race account', 'account_type' => 'REGULAR', 'bank_name' => 'Race Bank', 'bank_account_number' => '001', 'initial_balance' => '1000.00'];
        $worker = <<<'PHP'
require 'vendor/autoload.php';
$app = require 'bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Http\Kernel::class);
$kernel->bootstrap();
if ($app['db']->connection()->getDatabaseName() !== 'finmate_auth_test') { exit(2); }
$app['db']->connection()->getPdo();
$dir = getenv('ACC_RACE_DIR');
file_put_contents($dir.'/ready-'.getenv('ACC_RACE_WORKER'), 'ready');
$deadline = microtime(true) + 15;
while (!is_file($dir.'/go')) {
    if (microtime(true) > $deadline) { exit(3); }
    usleep(1000);
}
$request = Illuminate\Http\Request::create('/api/v1/accounts', 'POST', [], [], [], [
    'HTTP_ACCEPT' => 'application/json', 'CONTENT_TYPE' => 'application/json',
    'HTTP_AUTHORIZATION' => 'Bearer '.getenv('ACC_RACE_TOKEN'),
], getenv('ACC_RACE_PAYLOAD'));
$response = $kernel->handle($request);
echo json_encode(['status' => $response->getStatusCode()]);
$kernel->terminate($request, $response);
PHP;
        try {
            foreach ([1, 2] as $i) {
                $process = new Process([PHP_BINARY, '-r', $worker], base_path(), [
                    'ACC_RACE_DIR' => $dir, 'ACC_RACE_WORKER' => (string) $i,
                    'ACC_RACE_TOKEN' => $token, 'ACC_RACE_PAYLOAD' => json_encode($payload),
                    'APP_ENV' => 'testing', 'DB_CONNECTION' => 'pgsql',
                    'DB_HOST' => config('database.connections.pgsql.host'),
                    'DB_PORT' => (string) config('database.connections.pgsql.port'),
                    'DB_DATABASE' => 'finmate_auth_test',
                    'DB_USERNAME' => config('database.connections.pgsql.username'),
                    'DB_PASSWORD' => (string) config('database.connections.pgsql.password'),
                    'DB_SSLMODE' => 'disable', 'CACHE_STORE' => 'array',
                ]);
                $process->setTimeout(45);
                $workers[] = $process;
                $process->start();
            }
            $deadline = microtime(true) + 15;
            while (!is_file($dir.'/ready-1') || !is_file($dir.'/ready-2')) {
                $this->assertLessThan($deadline, microtime(true), 'Both workers must reach the start barrier');
                usleep(10000);
            }
            touch($dir.'/go');
            $statuses = [];
            foreach ($workers as $process) {
                $process->wait();
                $this->assertTrue($process->isSuccessful(), 'Worker failed to complete');
                $result = json_decode($process->getOutput(), true, 512, JSON_THROW_ON_ERROR);
                $statuses[] = $result['status'];
            }
            sort($statuses);
            fwrite(STDERR, "\nTC-IT-ACC-030 statuses ".json_encode($statuses)."\n");
            $this->assertSame([201, 409], $statuses);
            $this->assertSame(1, Account::query()->where('user_id', $user->user_id)->where('bank_name', 'Race Bank')->where('bank_account_number', '001')->count());
        } finally {
            foreach ($workers as $process) {
                if ($process->isRunning()) { $process->stop(); }
            }
            $user->tokens()->delete();
            Account::query()->where('user_id', $user->user_id)->delete();
            $user->delete();
            foreach (glob($dir.'/*') ?: [] as $file) { unlink($file); }
            rmdir($dir);
        }
    }
}
