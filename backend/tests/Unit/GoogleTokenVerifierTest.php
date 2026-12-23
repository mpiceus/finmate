<?php

namespace Tests\Unit;

use PHPUnit\Framework\TestCase;
use Symfony\Component\Process\Process;

class GoogleTokenVerifierTest extends TestCase
{
    private function verifyFixture(string $scenario): array
    {
        $worker = <<<'PHP'
        namespace Google {
            class Client {
                public static int $calls = 0;
                public function __construct(array $config = []) {}
                public function verifyIdToken($token) {
                    self::$calls++;
                    if ($token !== 'fixture-token') throw new \LogicException('Unexpected token');
                    $payload = ['sub'=>'fixture-subject','aud'=>'fixture-client','iss'=>'https://accounts.google.com','exp'=>time()+3600,'email_verified'=>true,'email'=>'USER@example.com','name'=>' Fixture User '];
                    switch ($GLOBALS['argv'][1]) {
                        case 'false': return false;
                        case 'exception': throw new \RuntimeException('fixture SDK failure');
                        case 'aud': $payload['aud']='wrong-client'; break;
                        case 'exp': $payload['exp']=time()-1; break;
                        case 'iss': $payload['iss']='invalid'; break;
                        case 'verified': $payload['email_verified']=false; break;
                        case 'sub': unset($payload['sub']); break;
                    }
                    return $payload;
                }
            }
        }
        namespace {
            require 'vendor/autoload.php';
            $app = require 'bootstrap/app.php';
            $app->make(\Illuminate\Contracts\Console\Kernel::class)->bootstrap();
            config(['services.google.client_id'=>'fixture-client']);
            try {
                $identity = (new \App\Services\GoogleTokenVerifier())->verify('fixture-token');
                $result = ['subject'=>$identity->subject,'email'=>$identity->email,'name'=>$identity->fullName];
            } catch (\App\Exceptions\InvalidGoogleToken $e) {
                $result = ['exception'=>get_class($e)];
            }
            $result['calls'] = \Google\Client::$calls;
            echo json_encode($result);
        }
        PHP;
        $process = new Process([PHP_BINARY, '-r', $worker, $scenario], dirname(__DIR__, 2), ['APP_ENV'=>'testing','DB_CONNECTION'=>'pgsql','DB_HOST'=>'127.0.0.1','DB_PORT'=>'55432','DB_DATABASE'=>'finmate_auth_test','DB_USERNAME'=>'finmate_test','DB_PASSWORD'=>'','DB_URL'=>'','CACHE_STORE'=>'array','SESSION_DRIVER'=>'array','QUEUE_CONNECTION'=>'sync','MAIL_MAILER'=>'array']);
        $process->setTimeout(30);
        $process->mustRun();
        $result = json_decode($process->getOutput(), true, 512, JSON_THROW_ON_ERROR);
        $this->assertSame(1, $result['calls']);
        return $result;
    }

    public function test_tc_ut_aut_001(): void
    {
        $result = $this->verifyFixture('valid');
        $this->assertSame('fixture-subject', $result['subject']);
        $this->assertSame('user@example.com', $result['email']);
        $this->assertSame('Fixture User', $result['name']);
    }

    public function test_tc_ut_aut_002(): void
    {
        $this->assertSame(\App\Exceptions\InvalidGoogleToken::class, $this->verifyFixture('false')['exception']);
    }

    public function test_tc_ut_aut_003(): void
    {
        $this->assertSame(\App\Exceptions\InvalidGoogleToken::class, $this->verifyFixture('exception')['exception']);
    }

    public function test_tc_ut_aut_004(): void
    {
        $this->assertSame(\App\Exceptions\InvalidGoogleToken::class, $this->verifyFixture('aud')['exception']);
    }

    public function test_tc_ut_aut_005(): void
    {
        $this->assertSame(\App\Exceptions\InvalidGoogleToken::class, $this->verifyFixture('exp')['exception']);
    }

    public function test_tc_ut_aut_006(): void
    {
        $this->assertSame(\App\Exceptions\InvalidGoogleToken::class, $this->verifyFixture('iss')['exception']);
    }

    public function test_tc_ut_aut_007(): void
    {
        $this->assertSame(\App\Exceptions\InvalidGoogleToken::class, $this->verifyFixture('verified')['exception']);
    }

    public function test_tc_ut_aut_008(): void
    {
        $this->assertSame(\App\Exceptions\InvalidGoogleToken::class, $this->verifyFixture('sub')['exception']);
    }

}
