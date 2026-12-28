<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\DB;
use Symfony\Component\Process\Process;
use Tests\TestCase;

class AuthConcurrencyTest extends TestCase
{
    public function test_tc_it_aut_004(): void
    {
        $this->runConcurrentRegistration(false);
    }

    public function test_tc_it_aut_074(): void
    {
        $this->runConcurrentRegistration(true);
    }

    private function runConcurrentRegistration(bool $checkResponse): void
    {
        if (config('database.connections.pgsql.database') !== 'finmate_auth_test' || ! app()->environment('testing')) {
            throw new \RuntimeException('Unsafe concurrency cleanup environment');
        }
        $email = 'race-'.bin2hex(random_bytes(8)).'@example.com';
        $dir = sys_get_temp_dir().'/finmate-race-'.bin2hex(random_bytes(8));
        mkdir($dir, 0700);
        $worker = <<<'PHP'
        require 'vendor/autoload.php';
        $app = require 'bootstrap/app.php';
        $kernel = $app->make(Illuminate\Contracts\Http\Kernel::class);
        $kernel->bootstrap();
        $db = config('database.connections.pgsql');
        if (config('database.default') !== 'pgsql' || $db['host'] !== '127.0.0.1' || (string) $db['port'] !== (getenv('GITHUB_ACTIONS') === 'true' ? (string) getenv('DB_PORT') : '55432') || $db['database'] !== 'finmate_auth_test' || config('app.env') !== 'testing') {
            throw new RuntimeException('Unsafe test environment');
        }
        [$dir, $slot, $email] = array_slice($argv, 1);
        $request = Illuminate\Http\Request::create('/api/v1/auth/register', 'POST', [], [], [], ['CONTENT_TYPE'=>'application/json','HTTP_ACCEPT'=>'application/json'], json_encode(['full_name'=>'Race User','email'=>$email,'password'=>'FinMate123!','password_confirmation'=>'FinMate123!']));
        touch($dir.'/ready-'.$slot);
        $deadline = microtime(true)+15;
        while (!file_exists($dir.'/go')) {
            if (microtime(true)>$deadline) throw new RuntimeException('Barrier timeout');
            usleep(1000);
        }
        $app->make(Illuminate\Contracts\Debug\ExceptionHandler::class)->reportable(function (Throwable $e) {
            $info = $e instanceof Illuminate\Database\QueryException ? $e->errorInfo : null;
            fwrite(STDERR, 'AUT-RACE-EXCEPTION '.json_encode(['class'=>get_class($e),'sqlstate'=>$info[0] ?? null,'driver_code'=>$info[1] ?? null]).PHP_EOL);
        });
        $response = $kernel->handle($request);
        $kernel->terminate($request, $response);
        $body = json_decode($response->getContent(), true);
        echo json_encode(['status'=>$response->getStatusCode(), 'email_error'=>isset($body['errors']['email'])]);
        PHP;
        $processes = [];
        try {
            foreach ([1, 2] as $slot) {
                $process = new Process([PHP_BINARY, '-r', $worker, $dir, (string) $slot, $email], base_path(), ['APP_ENV'=>'testing','DB_CONNECTION'=>'pgsql','DB_HOST'=>'127.0.0.1','DB_PORT'=>(string) config('database.connections.pgsql.port'),'DB_DATABASE'=>'finmate_auth_test','DB_USERNAME'=>'finmate_test','DB_PASSWORD'=>'','DB_URL'=>'','DB_SSLMODE'=>'disable','CACHE_STORE'=>'array','SESSION_DRIVER'=>'array','QUEUE_CONNECTION'=>'sync','MAIL_MAILER'=>'array','AI_SERVICE_ENABLED'=>'false']);
                $process->setTimeout(30);
                $processes[] = $process;
                $process->start();
            }
            $deadline = microtime(true)+15;
            while (!file_exists($dir.'/ready-1') || !file_exists($dir.'/ready-2')) {
                if (microtime(true)>$deadline) $this->fail('Workers did not reach concurrency barrier');
                usleep(10000);
            }
            touch($dir.'/go');
            $statuses = [];
            $results = [];
            foreach ($processes as $process) {
                $process->wait();
                foreach (explode(PHP_EOL, $process->getErrorOutput()) as $line) {
                    if (str_starts_with($line, 'AUT-RACE-EXCEPTION ')) fwrite(STDERR, $line.PHP_EOL);
                }
                $this->assertTrue($process->isSuccessful(), $process->getErrorOutput());
                $result = json_decode($process->getOutput(), true, 512, JSON_THROW_ON_ERROR);
                $results[] = $result;
                $statuses[] = $result['status'];
            }
            fwrite(STDERR, 'AUT-004 HTTP statuses: '.json_encode($statuses).PHP_EOL);
            $this->assertSame(1, DB::table('users')->where('email', $email)->count());
            $id = DB::table('users')->where('email', $email)->value('user_id');
            $this->assertSame(1, DB::table('accounts')->where('user_id', $id)->count());
            $this->assertSame(1, DB::table('accounts')->where('user_id', $id)->where('account_type', 'CASH')->count());
            $this->assertSame(57, DB::table('categories')->where('user_id', $id)->count());
            if ($checkResponse) {
                sort($statuses);
                $this->assertSame([201, 422], $statuses);
                foreach ($results as $result) {
                    if ($result['status'] === 422) $this->assertTrue($result['email_error']);
                }
            }
        } finally {
            foreach ($processes as $process) {
                if ($process->isRunning()) $process->stop();
            }
            foreach (glob($dir.'/*') ?: [] as $file) unlink($file);
            rmdir($dir);
            // Dedicated ephemeral CI database: remove only this test's generated user.
            $ids = DB::table('users')->where('email', $email)->pluck('user_id');
            foreach ($ids as $id) {
                DB::table('personal_access_tokens')->where('tokenable_type', \App\Models\User::class)->where('tokenable_id', $id)->delete();
                DB::table('accounts')->where('user_id', $id)->delete();
                DB::table('categories')->where('user_id', $id)->delete();
                DB::table('users')->where('user_id', $id)->delete();
            }
        }
    }
}
