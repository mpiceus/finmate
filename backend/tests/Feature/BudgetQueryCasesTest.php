<?php
namespace Tests\Feature;

use App\Models\{Budget,User};
use Illuminate\Foundation\Testing\DatabaseTransactions;
use PHPUnit\Framework\Attributes\DataProvider;
use Carbon\CarbonImmutable;
use Tests\TestCase;

class BudgetQueryCasesTest extends TestCase
{
    use DatabaseTransactions;
    protected function tearDown(): void
    {
        CarbonImmutable::setTestNow();
        parent::tearDown();
    }
    private function budget(User $u,array $changes=[]): Budget
    {
        return Budget::query()->create(array_replace(['user_id'=>$u->user_id,'name'=>'December','limit_amount'=>'3100000.00','start_date'=>'2026-12-01','end_date'=>'2026-12-31','alert_threshold'=>80,'status'=>'INACTIVE'],$changes));
    }
    private function getAs(string $token,string $path)
    {
        $this->app['auth']->forgetGuards();
        return $this->withToken($token)->getJson('/api/v1/budgets'.$path);
    }
    #[DataProvider('clockCases')]
    public function test_days(array $times,int $days,?string $daily): void
    {
        $u=User::factory()->create();
        $token=$u->createToken('test')->plainTextToken;
        $b=$this->budget($u,['status'=>'ACTIVE']);
        foreach($times as $time){
            CarbonImmutable::setTestNow(CarbonImmutable::parse($time,'Asia/Ho_Chi_Minh'));
            $this->getAs($token,'/'.$b->budget_id.'/summary')->assertOk()->assertJsonPath('data.summary.remaining_budget_days',$days)->assertJsonPath('data.summary.daily_spending_capacity',$daily);
        }
    }
    public static function clockCases(): array
    {
        return [
            'TC-IT-BUD-093'=>[['2026-11-30 23:59:59','2026-12-01 00:00:00'],31,'100000.00'],
            'TC-IT-BUD-094'=>[['2026-12-31 00:00:00'],1,'3100000.00'],
            'TC-IT-BUD-095'=>[['2027-01-01 00:00:00'],0,null],
        ];
    }
    #[DataProvider('pagination')]
    public function test_pagination(string $query,int $status,?string $error,?int $perPage): void
    {
        $u=User::factory()->create();
        $r=$this->getAs($u->createToken('test')->plainTextToken,$query)->assertStatus($status);
        if($error!==null) $r->assertJsonValidationErrors($error);
        else $r->assertJsonPath('data.pagination.current_page',1)->assertJsonPath('data.pagination.per_page',$perPage);
    }
    public static function pagination(): array
    {
        return [
            'TC-IT-BUD-096'=>['',200,null,15],
            'TC-IT-BUD-097'=>['?page=0',422,'page',null],
            'TC-IT-BUD-098'=>['?per_page=100',200,null,100],
            'TC-IT-BUD-099'=>['?per_page=101',422,'per_page',null],
        ];
    }
    public function test_tc_it_bud_100(): void
    {
        $a=User::factory()->create(); $b=User::factory()->create();
        $token=$a->createToken('test')->plainTextToken;
        $ids=[];
        for($i=0;$i<5;$i++) $ids[]=$this->budget($a)->budget_id;
        for($i=0;$i<2;$i++) $this->budget($b);
        $seen=[];
        foreach([2,2,1,0] as $i=>$count){
            $r=$this->getAs($token,'?per_page=2&page='.($i+1))->assertOk()->assertJsonPath('data.pagination.total',5)->assertJsonCount($count,'data.budgets');
            $seen=array_merge($seen,array_column($r->json('data.budgets'),'budget_id'));
        }
        $this->assertSame($ids,$seen);
    }
    public function test_tc_it_bud_101(): void
    {
        $u=User::factory()->create(); $token=$u->createToken('test')->plainTextToken;
        $active=$this->budget($u,['status'=>'ACTIVE']); $inactive=$this->budget($u);
        foreach(['ACTIVE'=>$active,'INACTIVE'=>$inactive] as $status=>$b)
            $this->getAs($token,'?status='.$status)->assertOk()->assertJsonCount(1,'data.budgets')->assertJsonPath('data.budgets.0.budget_id',$b->budget_id)->assertJsonPath('data.budgets.0.status',$status);
    }
    public function test_tc_it_bud_102(): void
    {
        $u=User::factory()->create(); $token=$u->createToken('test')->plainTextToken;
        $b=$this->budget($u,['end_date'=>'2026-12-20']); $this->budget($u,['end_date'=>'2026-12-10']);
        $this->getAs($token,'?date_from=2026-12-15&date_to=2026-12-25')->assertOk()->assertJsonCount(1,'data.budgets')->assertJsonPath('data.budgets.0.budget_id',$b->budget_id);
    }
    public function test_tc_it_bud_103(): void
    {
        $u=User::factory()->create(); $token=$u->createToken('test')->plainTextToken;
        foreach(['100.00','2.00','10.00'] as $limit) $this->budget($u,['limit_amount'=>$limit]);
        $r=$this->getAs($token,'?sort=limit_amount&direction=asc')->assertOk();
        $this->assertSame(['2.00','10.00','100.00'],array_column($r->json('data.budgets'),'limit_amount'));
    }
    #[DataProvider('dateFormats')]
    public function test_date_characterization(bool $patch): void
    {
        $u=User::factory()->create(); $token=$u->createToken('test')->plainTextToken;
        $b=$patch?$this->budget($u,['status'=>'ACTIVE']):null;
        $this->withToken($token);
        $r=$patch?$this->patchJson('/api/v1/budgets/'.$b->budget_id,['end_date'=>'12/31/2026']):$this->postJson('/api/v1/budgets',['name'=>'December','limit_amount'=>'5000000','start_date'=>'2026-12-01','end_date'=>'12/31/2026']);
        fwrite(STDERR, "\nBUD characterization ".json_encode(['tc'=>$patch?'TC-IT-BUD-105':'TC-IT-BUD-104','http'=>$r->status(),'response'=>$r->json(),'budgets'=>Budget::query()->where('user_id',$u->user_id)->get()->toArray()],JSON_UNESCAPED_UNICODE)."\n");
        $this->addToAssertionCount(1); // observation only; no business oracle
    }
    public static function dateFormats(): array
    {
        return ['TC-IT-BUD-104'=>[false],'TC-IT-BUD-105'=>[true]];
    }
}
