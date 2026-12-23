<?php

namespace Tests\Unit;

use App\Exceptions\InvalidGoogleToken;
use App\Services\GoogleTokenVerifier;
use Mockery;
use PHPUnit\Framework\Attributes\RunTestsInSeparateProcesses;
use PHPUnit\Framework\Attributes\PreserveGlobalState;
use RuntimeException;
use Tests\TestCase;

#[RunTestsInSeparateProcesses]
#[PreserveGlobalState(false)]
class GoogleTokenVerifierTest extends TestCase
{
    protected function setUp(): void
    {
        parent::setUp();
        config(['services.google.client_id' => 'fixture-client']);
    }

    private function payload(): array
    {
        return [
            'sub' => 'fixture-subject',
            'aud' => 'fixture-client',
            'iss' => 'https://accounts.google.com',
            'exp' => time() + 3600,
            'email_verified' => true,
            'email' => 'USER@example.com',
            'name' => ' Fixture User ',
        ];
    }

    public function test_tc_ut_aut_001(): void
    {
        $payload = $this->payload();
        
        $sdk = Mockery::mock('overload:Google\\Client');
        $sdk->shouldReceive('verifyIdToken')->once()->with('fixture-token')->andReturn($payload);
        $identity = (new GoogleTokenVerifier())->verify('fixture-token');
        $this->assertSame('fixture-subject', $identity->subject);
        $this->assertSame('user@example.com', $identity->email);
        $this->assertSame('Fixture User', $identity->fullName);
    }

    public function test_tc_ut_aut_002(): void
    {
        $payload = $this->payload();
        $payload = false;
        $sdk = Mockery::mock('overload:Google\\Client');
        $sdk->shouldReceive('verifyIdToken')->once()->with('fixture-token')->andReturn($payload);
        $this->expectException(InvalidGoogleToken::class);
        (new GoogleTokenVerifier())->verify('fixture-token');
    }

    public function test_tc_ut_aut_003(): void
    {
        $payload = $this->payload();
        
        $sdk = Mockery::mock('overload:Google\\Client');
        $sdk->shouldReceive('verifyIdToken')->once()->with('fixture-token')->andThrow(new RuntimeException('fixture SDK failure'));
        $this->expectException(InvalidGoogleToken::class);
        (new GoogleTokenVerifier())->verify('fixture-token');
    }

    public function test_tc_ut_aut_004(): void
    {
        $payload = $this->payload();
        $payload['aud'] = 'wrong-client';
        $sdk = Mockery::mock('overload:Google\\Client');
        $sdk->shouldReceive('verifyIdToken')->once()->with('fixture-token')->andReturn($payload);
        $this->expectException(InvalidGoogleToken::class);
        (new GoogleTokenVerifier())->verify('fixture-token');
    }

    public function test_tc_ut_aut_005(): void
    {
        $payload = $this->payload();
        $payload['exp'] = time() - 1;
        $sdk = Mockery::mock('overload:Google\\Client');
        $sdk->shouldReceive('verifyIdToken')->once()->with('fixture-token')->andReturn($payload);
        $this->expectException(InvalidGoogleToken::class);
        (new GoogleTokenVerifier())->verify('fixture-token');
    }

    public function test_tc_ut_aut_006(): void
    {
        $payload = $this->payload();
        $payload['iss'] = 'invalid';
        $sdk = Mockery::mock('overload:Google\\Client');
        $sdk->shouldReceive('verifyIdToken')->once()->with('fixture-token')->andReturn($payload);
        $this->expectException(InvalidGoogleToken::class);
        (new GoogleTokenVerifier())->verify('fixture-token');
    }

    public function test_tc_ut_aut_007(): void
    {
        $payload = $this->payload();
        $payload['email_verified'] = false;
        $sdk = Mockery::mock('overload:Google\\Client');
        $sdk->shouldReceive('verifyIdToken')->once()->with('fixture-token')->andReturn($payload);
        $this->expectException(InvalidGoogleToken::class);
        (new GoogleTokenVerifier())->verify('fixture-token');
    }

    public function test_tc_ut_aut_008(): void
    {
        $payload = $this->payload();
        unset($payload['sub']);
        $sdk = Mockery::mock('overload:Google\\Client');
        $sdk->shouldReceive('verifyIdToken')->once()->with('fixture-token')->andReturn($payload);
        $this->expectException(InvalidGoogleToken::class);
        (new GoogleTokenVerifier())->verify('fixture-token');
    }
}
