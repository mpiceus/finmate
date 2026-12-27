<?php
namespace Tests\Unit;
use Tests\TestCase;
use App\Services\GoogleTokenVerifier;
use App\Exceptions\InvalidGoogleToken;
use PHPUnit\Framework\Attributes\RunInSeparateProcess;
use PHPUnit\Framework\Attributes\PreserveGlobalState;
class GoogleClaimsSecurityTest extends TestCase {
    #[RunInSeparateProcess]
    #[PreserveGlobalState(false)]
    public function test_SEC041_verifier(): void {
        config(['services.google.client_id'=>'synthetic-client']);
        \Mockery::mock('overload:Google\\Client')->shouldReceive('verifyIdToken')->once()->andReturn(false);
        $this->expectException(InvalidGoogleToken::class);
        (new GoogleTokenVerifier)->verify('synthetic-invalid');
    }
    #[RunInSeparateProcess]
    #[PreserveGlobalState(false)]
    public function test_SEC042_claims(): void {
        config(['services.google.client_id'=>'synthetic-client']);
        $good=['sub'=>'synthetic-sub','aud'=>'synthetic-client','iss'=>'accounts.google.com','exp'=>time()+600,'email_verified'=>true,'email'=>'synthetic@example.com'];
        $variants=[];
        foreach(['exp'=>time()-1,'aud'=>'other-client','iss'=>'invalid-issuer','email_verified'=>false] as $key=>$value) $variants[]=array_replace($good,[$key=>$value]);
        $missing=$good; unset($missing['sub']); $variants[]=$missing;
        $mock=\Mockery::mock('overload:Google\\Client');
        $mock->shouldReceive('verifyIdToken')->andReturn($good,...$variants);
        $verifier=new GoogleTokenVerifier;
        $this->assertInstanceOf(\App\Data\GoogleIdentity::class,$verifier->verify('synthetic-control'));
        foreach($variants as $i=>$variant) {
            try { $verifier->verify('synthetic-claim-'.$i); $this->fail('Invalid claim accepted: '.$i); }
            catch(InvalidGoogleToken $e) { $this->assertInstanceOf(InvalidGoogleToken::class,$e); }
        }
    }
}
