<?php
namespace Tests\Feature;

use App\Models\{Budget,User};
use Illuminate\Support\Facades\DB;
use PHPUnit\Framework\Attributes\DataProvider;
use Symfony\Component\Process\Process;
use Tests\TestCase;

class BudgetConcurrencyCasesTest extends TestCase
{
    #[DataProvider('cases')]
    public function test_concurrent_requests(string $mode,array $expected,int $count): void
    {
        $this->assertSame('pgsql',config('database.default'));
        $this->assertSame('finmate_auth_test',DB::connection()->getDatabaseName());
        $this->assertSame(0,DB::transactionLevel(),'Fixtures must be committed');
        $u=User::factory()->create();
        $token=$u->createToken('concurrency')->plainTextToken;
        $dir=sys_get_temp_dir().'/bud-'.bin2hex(random_bytes(8));
        mkdir($dir,0700);
        $workers=[];
        try {
            $payload=['name'=>'Concurrent','limit_amount'=>'5000000.00','start_date'=>'2026-12-10','end_date'=>'2026-12-20'];
            $requests=[];
            for($i=0;$i<2;$i++){
                $p=$payload;
                if($mode==='disjoint'){
                    $p['start_date']=$i?'2026-12-16':'2026-12-01';
                    $p['end_date']=$i?'2026-12-31':'2026-12-15';
                }
                if($mode==='activate'){
                    $b=Budget::query()->create([...$p,'user_id'=>$u->user_id,'status'=>'INACTIVE','alert_threshold'=>80]);
                    $requests[]=['PATCH','/api/v1/budgets/'.$b->budget_id,['status'=>'ACTIVE']];
                } else $requests[]=['POST','/api/v1/budgets',$p];
            }
            $script= <<<'PHP'
<?php
require getcwd().'/vendor/autoload.php';
$app=require getcwd().'/bootstrap/app.php';
$kernel=$app->make(Illuminate\Contracts\Http\Kernel::class);
$kernel->bootstrap();
if(config('database.default')!=='pgsql'||Illuminate\Support\Facades\DB::connection()->getDatabaseName()!=='finmate_auth_test') throw new RuntimeException('Unsafe database');
[$method,$uri,$payload]=json_decode($argv[1],true,512,JSON_THROW_ON_ERROR);
$dir=$argv[2]; $index=$argv[3];
$pid=Illuminate\Support\Facades\DB::selectOne('select pg_backend_pid() as pid')->pid;
file_put_contents($dir.'/ready'.$index,(string)$pid);
$deadline=microtime(true)+20;
while(!file_exists($dir.'/go')){
    if(microtime(true)>$deadline) throw new RuntimeException('Barrier timeout');
    usleep(1000);
}
$request=Illuminate\Http\Request::create($uri,$method,[],[],[],['HTTP_ACCEPT'=>'application/json','CONTENT_TYPE'=>'application/json','HTTP_AUTHORIZATION'=>'Bearer '.getenv('BUD_TEST_TOKEN')],json_encode($payload));
$response=$kernel->handle($request);
$kernel->terminate($request,$response);
echo json_encode(['status'=>$response->getStatusCode(),'body'=>$response->getContent()]);
PHP;
            file_put_contents($dir.'/worker.php',$script);
            $env=['APP_ENV'=>'testing','DB_CONNECTION'=>'pgsql','DB_HOST'=>'127.0.0.1','DB_PORT'=>(string) config('database.connections.pgsql.port'),'DB_DATABASE'=>'finmate_auth_test','DB_USERNAME'=>'finmate_test','DB_PASSWORD'=>'','DB_SSLMODE'=>'disable','DB_URL'=>'','MAIL_MAILER'=>'array','CACHE_STORE'=>'array','SESSION_DRIVER'=>'array','QUEUE_CONNECTION'=>'sync','AI_SERVICE_ENABLED'=>'false','BUD_TEST_TOKEN'=>$token];
            foreach($requests as $i=>$request){
                $worker=new Process([PHP_BINARY,$dir.'/worker.php',json_encode($request),$dir,(string)$i],base_path(),$env,null,40);
                $worker->start(); $workers[]=$worker;
            }
            $deadline=microtime(true)+20;
            while(!is_file($dir.'/ready0')||!is_file($dir.'/ready1')){
                foreach($workers as $worker) if(!$worker->isRunning()) $this->fail('Worker exited before barrier: '.$worker->getErrorOutput());
                if(microtime(true)>$deadline) $this->fail('Workers did not reach barrier');
                usleep(10000);
            }
            $this->assertNotSame(file_get_contents($dir.'/ready0'),file_get_contents($dir.'/ready1'));
            touch($dir.'/go');
            $statuses=[];
            foreach($workers as $worker){
                $worker->wait();
                $this->assertTrue($worker->isSuccessful(),$worker->getErrorOutput());
                $result=json_decode($worker->getOutput(),true,512,JSON_THROW_ON_ERROR);
                $statuses[]=$result['status'];
            }
            sort($statuses); sort($expected);
            $this->assertSame($expected,$statuses);
            $active=Budget::query()->where('user_id',$u->user_id)->where('status','ACTIVE')->orderBy('start_date')->get();
            $this->assertCount($count,$active);
            if($count===2) $this->assertTrue($active[0]->end_date->lt($active[1]->start_date));
        } finally {
            foreach($workers as $worker) if($worker->isRunning()) $worker->stop(1);
            DB::table('budget_goal_allocation_snapshots')->whereIn('budget_id',Budget::query()->where('user_id',$u->user_id)->select('budget_id'))->delete();
            Budget::query()->where('user_id',$u->user_id)->delete();
            $u->tokens()->delete();
            $u->delete();
            foreach(glob($dir.'/*')?:[] as $file) unlink($file);
            rmdir($dir);
        }
    }
    public static function cases(): array
    {
        return ['TC-IT-BUD-034'=>['overlap',[201,409],1],'TC-IT-BUD-107'=>['activate',[200,409],1],'TC-IT-BUD-108'=>['disjoint',[201,201],2]];
    }
}
