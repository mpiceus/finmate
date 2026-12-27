<?php
namespace Tests\Feature;
use Tests\TestCase;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use App\Services\OccurrenceMaterializationService;
use App\Contracts\GoogleIdTokenVerifier;
use App\Exceptions\InvalidGoogleToken;
use App\Services\GoogleTokenVerifier;
class ExtendedSecurityTest extends TestCase {
    use RefreshDatabase;
    private const S='/api/v1/internal/scheduler/recurring-materialization';
    private function snapshot(): array {
        return [DB::table('recurring_occurrences')->count(),DB::table('transactions')->count()];
    }
    public function test_SEC040(): void {
        $body=['email'=>'sec-local@example.com','password'=>'synthetic-wrong'];
        for($i=0;$i<10;$i++) $this->withServerVariables(['REMOTE_ADDR'=>'192.0.2.10'])->postJson('/api/v1/auth/login',$body)->assertStatus(401);
        $this->withServerVariables(['REMOTE_ADDR'=>'192.0.2.10'])->postJson('/api/v1/auth/login',$body)->assertStatus(429);
        $this->withServerVariables(['REMOTE_ADDR'=>'192.0.2.11'])->postJson('/api/v1/auth/login',$body)->assertStatus(401);
    }
    public function test_SEC041_api_mapping(): void {
        $before=[DB::table('users')->count(),DB::table('personal_access_tokens')->count()];
        $this->mock(GoogleIdTokenVerifier::class)->shouldReceive('verify')->once()->andThrow(new InvalidGoogleToken('Invalid Google ID token.'));
        $this->postJson('/api/v1/auth/google',['id_token'=>'synthetic-invalid'])->assertStatus(401);
        $this->assertSame($before,[DB::table('users')->count(),DB::table('personal_access_tokens')->count()]);
    }
    public function test_SEC046(): void {
        $before=$this->snapshot();
        $this->mock(OccurrenceMaterializationService::class)->shouldNotReceive('materializeAll');
        foreach([null,'short'] as $secret) {
            config(['services.scheduler.secret'=>$secret]);
            $this->postJson(self::S)->assertStatus(503);
            $this->assertSame($before,$this->snapshot());
        }
    }
    public function test_SEC047(): void {
        config(['services.scheduler.secret'=>str_repeat('s',40)]);
        $before=$this->snapshot();
        $this->mock(OccurrenceMaterializationService::class)->shouldNotReceive('materializeAll');
        $this->postJson(self::S)->assertStatus(401);
        $this->postJson(self::S,[],['X-Scheduler-Secret'=>str_repeat('x',40)])->assertStatus(401);
        $this->assertSame($before,$this->snapshot());
    }
    public function test_SEC048(): void {
        config(['services.scheduler.secret'=>str_repeat('s',40)]);
        $before=$this->snapshot();
        $this->mock(OccurrenceMaterializationService::class)->shouldNotReceive('materializeAll');
        for($i=0;$i<6;$i++) $this->postJson(self::S)->assertStatus(401);
        $this->postJson(self::S)->assertStatus(429);
        $this->assertSame($before,$this->snapshot());
    }
    public function test_SEC054(): void {
        config(['services.scheduler.secret'=>str_repeat('s',40)]);
        $this->mock(OccurrenceMaterializationService::class)->shouldReceive('materializeAll')->once()->andReturn(1);
        $this->postJson(self::S,[],['X-Scheduler-Secret'=>str_repeat('s',40)])->assertOk()->assertJsonPath('success',true)->assertJsonPath('data.created_count',1);
    }
}
