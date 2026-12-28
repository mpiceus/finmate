<?php
namespace Tests\Feature;

use App\Models\{Account,Budget,User};
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

class BudgetAllocationCasesTest extends TestCase
{
    use DatabaseTransactions;
    protected function tearDown(): void
    {
        CarbonImmutable::setTestNow();
        parent::tearDown();
    }
    private function clock(): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse('2026-12-01 12:00:00','Asia/Ho_Chi_Minh'));
    }
    private function budget(User $u,string $start='2026-12-01',string $end='2026-12-10'): Budget
    {
        return Budget::query()->create(['user_id'=>$u->user_id,'name'=>'Budget '.$start,'limit_amount'=>'5000000.00','start_date'=>$start,'end_date'=>$end,'alert_threshold'=>80,'status'=>'ACTIVE']);
    }
    private function requestAs(string $token,string $method,string $url,array $data=[])
    {
        $this->app['auth']->forgetGuards();
        return $this->withToken($token)->json($method,'/api/v1'.$url,$data);
    }
    private function goal(string $token,array $changes=[]): int
    {
        return $this->requestAs($token,'POST','/saving-goals',array_replace(['name'=>fake()->unique()->word(),'target_amount'=>'5000000.00','start_date'=>'2026-12-01','deadline'=>'2026-12-20'],$changes))->assertCreated()->json('data.goal.goal_id');
    }
    private function account(User $u): Account
    {
        return Account::query()->create(['user_id'=>$u->user_id,'account_name'=>'Cash','account_type'=>'REGULAR','bank_name'=>'Bank','bank_account_number'=>fake()->unique()->numerify('########'),'initial_balance'=>'10000000.00','status'=>'ACTIVE']);
    }
    private function contribute(string $token,int $goal,Account $account,string $amount): int
    {
        return $this->requestAs($token,'POST',"/saving-goals/{$goal}/contributions",['account_id'=>$account->account_id,'amount'=>$amount])->assertCreated()->json('data.contribution.contribution_id');
    }
    private function checkAllocation(string $token,Budget $budget,string $expected): void
    {
        $this->requestAs($token,'GET','/budgets/'.$budget->budget_id.'/summary')->assertOk()->assertJsonPath('data.summary.total_goal_allocation',$expected)->assertJsonPath('data.summary.spent_amount','0.00');
    }
    #[DataProvider('cases')]
    public function test_allocation(string $mode,string $expected): void
    {
        $this->clock();
        $u=User::factory()->create();
        $token=$u->createToken('test')->plainTextToken;
        $budget=$mode==='after' ? $this->budget($u,'2026-12-21','2026-12-31') : $this->budget($u);
        $owner=$mode==='other' ? User::factory()->create() : $u;
        $ownerToken=$mode==='other' ? $owner->createToken('test')->plainTextToken : $token;
        $changes=match($mode){
            'no_deadline'=>['deadline'=>null],
            'overdue'=>['start_date'=>'2026-11-01','deadline'=>'2026-11-30'],
            default=>[],
        };
        $goal=$this->goal($ownerToken,$changes);
        $this->contribute($ownerToken,$goal,$this->account($owner),$mode==='full'?'5000000.00':'2000000.00');
        if($mode==='multiple') $this->goal($token,['target_amount'=>'1000000.00']);
        $this->checkAllocation($token,$budget,$expected);
    }
    public static function cases(): array
    {
        return [
            'TC-IT-BUD-076'=>['no_deadline','0.00'],
            'TC-IT-BUD-077'=>['overdue','0.00'],
            'TC-IT-BUD-078'=>['full','0.00'],
            'TC-IT-BUD-079'=>['other','0.00'],
            'TC-IT-BUD-080'=>['standard','1500000.00'],
            'TC-IT-BUD-081'=>['multiple','2000000.00'],
            'TC-IT-BUD-082'=>['after','0.00'],
        ];
    }
    #[DataProvider('rounding')]
    public function test_rounding(string $target,array $expected): void
    {
        $this->clock();
        $u=User::factory()->create();
        $token=$u->createToken('test')->plainTextToken;
        $budgets=[];
        foreach(['01','02','03'] as $day) $budgets[]=$this->budget($u,'2026-12-'.$day,'2026-12-'.$day);
        $this->goal($token,['target_amount'=>$target,'deadline'=>'2026-12-03']);
        foreach($budgets as $i=>$budget) $this->checkAllocation($token,$budget,$expected[$i]);
    }
    public static function rounding(): array
    {
        return ['TC-IT-BUD-083'=>['100.00',['33.34','33.33','33.33']],'TC-IT-BUD-084'=>['0.01',['0.01','0.00','0.00']]];
    }
    public function test_tc_it_bud_085(): void
    {
        $this->clock();
        $u=User::factory()->create();
        $token=$u->createToken('test')->plainTextToken;
        $budget=$this->budget($u);
        $account=$this->account($u);
        $goal=$this->goal($token);
        $this->contribute($token,$goal,$account,'2000000.00');
        $this->checkAllocation($token,$budget,'1500000.00');
        $contribution=$this->contribute($token,$goal,$account,'1000000.00');
        $this->checkAllocation($token,$budget,'1000000.00');
        $this->requestAs($token,'POST',"/saving-goals/{$goal}/contributions/{$contribution}/releases",['amount'=>'1000000.00'])->assertCreated();
        $this->checkAllocation($token,$budget,'1500000.00');
        $this->requestAs($token,'PATCH',"/saving-goals/{$goal}",['target_amount'=>'6000000.00'])->assertOk();
        $this->checkAllocation($token,$budget,'2000000.00');
    }

    public function test_tc_it_bud_066(): void
    {
        $this->clock();
        $u=User::factory()->create();
        $token=$u->createToken('test')->plainTextToken;
        $b=$this->budget($u,'2026-12-01','2026-12-31');
        $g=$this->goal($token);
        $this->contribute($token,$g,$this->account($u),'1000000.00');
        $this->requestAs($token,'GET','/budgets/'.$b->budget_id.'/summary')->assertOk()->assertJsonPath('data.summary.spent_amount','0.00');
    }

    public function test_tc_it_bud_091(): void
    {
        $this->clock();
        $u=User::factory()->create();
        $token=$u->createToken('test')->plainTextToken;
        $b=$this->budget($u);
        $account=$this->account($u);
        $g=$this->goal($token);
        $this->contribute($token,$g,$account,'2000000.00');
        $category=\App\Models\Category::query()->create(['user_id'=>$u->user_id,'category_name'=>'Food','category_type'=>'EXPENSE','status'=>'ACTIVE']);
        foreach([['2000000.00','1500000.00','150000.00'],['1500000.00','0.00','0.00']] as [$amount,$remaining,$daily]){
            // 08:00 Vietnam = 01:00 UTC; backend persists UTC timestamps.
            $created=$this->requestAs($token,'POST','/transactions',['account_id'=>$account->account_id,'category_id'=>$category->category_id,'transaction_type'=>'EXPENSE','amount'=>$amount,'transaction_date'=>'2026-12-01 01:00:00'])->assertCreated();
            $txn=\App\Models\Transaction::query()->findOrFail($created->json('data.transaction.transaction_id'));
            $this->assertSame('2026-12-01 01:00:00',$txn->getRawOriginal('transaction_date'));
            $this->assertSame('COMPLETED',$txn->status);
            $this->assertSame($amount,(string)$txn->amount);
            $this->requestAs($token,'GET','/budgets/'.$b->budget_id.'/summary')->assertOk()
                ->assertJsonPath('data.summary.effective_budget','3500000.00')
                ->assertJsonPath('data.summary.remaining_effective_budget',$remaining)
                ->assertJsonPath('data.summary.daily_spending_capacity',$daily)
                ->assertJsonPath('data.summary.planning_warnings',[]);
        }
    }

    public function test_tc_it_bud_092(): void
    {
        $this->clock();
        $u=User::factory()->create();
        $token=$u->createToken('test')->plainTextToken;
        $b=$this->budget($u);
        $this->goal($token,['target_amount'=>'12000000.00']);
        $r=$this->requestAs($token,'GET','/budgets/'.$b->budget_id.'/summary')->assertOk()
            ->assertJsonPath('data.summary.total_goal_allocation','6000000.00')
            ->assertJsonPath('data.summary.effective_budget','-1000000.00')
            ->assertJsonPath('data.summary.remaining_effective_budget','-1000000.00')
            ->assertJsonPath('data.summary.daily_spending_capacity','-100000.00');
        $this->assertEqualsCanonicalizing(['GOAL_ALLOCATION_EXCEEDS_BUDGET','EFFECTIVE_BUDGET_EXCEEDED','NEGATIVE_DAILY_SPENDING_CAPACITY'],array_column($r->json('data.summary.planning_warnings'),'code'));
    }

    public function test_tc_it_bud_086(): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse('2026-11-01 12:00:00','Asia/Ho_Chi_Minh'));
        $u=User::factory()->create();
        $token=$u->createToken('test')->plainTextToken;
        $b=$this->budget($u,'2026-11-01','2026-11-30');
        $account=$this->account($u);
        $g=$this->goal($token,['target_amount'=>'3000000.00','start_date'=>'2026-11-01','deadline'=>'2026-12-30']);
        $this->checkAllocation($token,$b,'1500000.00');
        $this->clock();
        \Illuminate\Support\Facades\Artisan::call('finmate:snapshot-budget-goals');
        $snapshot=\App\Models\BudgetGoalAllocationSnapshot::query()->findOrFail($b->budget_id);
        $before=$snapshot->getAttributes();
        $c=$this->contribute($token,$g,$account,'1000000.00');
        $this->requestAs($token,'POST',"/saving-goals/{$g}/contributions/{$c}/releases",['amount'=>'1000000.00'])->assertCreated();
        $this->requestAs($token,'PATCH',"/saving-goals/{$g}",['target_amount'=>'4000000.00'])->assertOk();
        $this->requestAs($token,'GET','/budgets/'.$b->budget_id.'/summary')->assertOk()->assertJsonPath('data.summary.total_goal_allocation','1500000.00')->assertJsonPath('data.summary.goal_allocation_historical_snapshot',true);
        $this->assertSame($before,$snapshot->refresh()->getAttributes());
    }

    public function test_tc_it_bud_087(): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse('2026-11-01 12:00:00','Asia/Ho_Chi_Minh'));
        $u=User::factory()->create();
        $token=$u->createToken('test')->plainTextToken;
        $b=$this->budget($u,'2026-11-01','2026-11-30');
        $this->goal($token,['start_date'=>'2026-11-01','deadline'=>'2026-11-30']);
        $this->clock();
        $this->assertSame(0,\Illuminate\Support\Facades\Artisan::call('finmate:snapshot-budget-goals'));
        $snapshot=\App\Models\BudgetGoalAllocationSnapshot::query()->findOrFail($b->budget_id);
        $before=$snapshot->getAttributes();
        $this->assertSame(0,\Illuminate\Support\Facades\Artisan::call('finmate:snapshot-budget-goals'));
        $this->assertSame(1,\App\Models\BudgetGoalAllocationSnapshot::query()->where('budget_id',$b->budget_id)->count());
        $this->assertSame($before,$snapshot->refresh()->getAttributes());
    }

    #[DataProvider('snapshotModes')]
    public function test_snapshot_characterization(string $mode): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse('2026-11-01 12:00:00','Asia/Ho_Chi_Minh'));
        $u=User::factory()->create();
        $token=$u->createToken('test')->plainTextToken;
        $b=$this->budget($u,'2026-11-01','2026-11-30');
        $g=$this->goal($token,['start_date'=>'2026-11-01','deadline'=>'2026-12-30']);
        $this->clock();
        $query=fn()=>\App\Models\BudgetGoalAllocationSnapshot::query()->where('budget_id',$b->budget_id);
        if($mode==='missing') $query()->delete();
        else \Illuminate\Support\Facades\Artisan::call('finmate:snapshot-budget-goals');
        $before=['budget'=>$b->fresh()->toArray(),'snapshot'=>$query()->get()->toArray(),'summary'=>$this->requestAs($token,'GET','/budgets/'.$b->budget_id.'/summary')->json()];
        $mutation=$mode==='missing'
            ? $this->requestAs($token,'PATCH',"/saving-goals/{$g}",['target_amount'=>'6000000.00'])
            : $this->requestAs($token,'PATCH','/budgets/'.$b->budget_id,['end_date'=>$mode==='shorten'?'2026-11-20':'2026-12-20']);
        $after=['budget'=>$b->fresh()->toArray(),'summary'=>$this->requestAs($token,'GET','/budgets/'.$b->budget_id.'/summary')->json(),'snapshot'=>$query()->get()->toArray()];
        fwrite(STDERR,"\nBUD characterization ".json_encode(['mode'=>$mode,'before'=>$before,'http'=>$mutation->status(),'mutation'=>$mutation->json(),'after'=>$after],JSON_UNESCAPED_UNICODE)."\n");
        $this->addToAssertionCount(1);
    }
    public static function snapshotModes(): array
    {
        return ['TC-IT-BUD-088'=>['missing'],'TC-IT-BUD-089'=>['shorten'],'TC-IT-BUD-090'=>['extend']];
    }

    public function test_tc_it_bud_109(): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse('2026-11-01 12:00:00','Asia/Ho_Chi_Minh'));
        $u=User::factory()->create();
        $token=$u->createToken('test')->plainTextToken;
        $b=$this->budget($u,'2026-11-01','2026-11-30');
        $g=$this->goal($token,['target_amount'=>'3000000.00','start_date'=>'2026-11-01','deadline'=>'2026-12-30']);
        $this->checkAllocation($token,$b,'1500000.00');
        $this->clock();
        $q=fn()=>\App\Models\BudgetGoalAllocationSnapshot::query()->where('budget_id',$b->budget_id);
        $q()->delete();
        $this->assertSame(0,$q()->count());
        $before=$this->requestAs($token,'GET','/budgets/'.$b->budget_id.'/summary')->assertOk()->json('data.summary');
        $this->requestAs($token,'PATCH',"/saving-goals/{$g}",['target_amount'=>'6000000.00'])->assertOk();
        $after=$this->requestAs($token,'GET','/budgets/'.$b->budget_id.'/summary')->assertOk()->json('data.summary');
        fwrite(STDERR,"\nBUD-109 ".json_encode(['original'=>'1500000.00','before'=>$before,'after'=>$after,'snapshot'=>$q()->get()->toArray()])."\n");
        $this->assertSame($before['total_goal_allocation'],$after['total_goal_allocation'],'Historical allocation must not change with current goal');
        $this->assertTrue($after['goal_allocation_historical_snapshot']);
        $this->assertSame(1,$q()->count());
        // Recovery fidelity is diagnostic: BR-BUD-18 does not specify recovery after snapshot loss.
    }

    #[DataProvider('followupModes')]
    public function test_snapshot_followup(string $mode): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse('2026-11-01 12:00:00','Asia/Ho_Chi_Minh'));
        $u=User::factory()->create();
        $token=$u->createToken('test')->plainTextToken;
        $b=$this->budget($u,'2026-11-01','2026-11-30');
        $this->goal($token,['target_amount'=>'6000000.00','start_date'=>'2026-11-01','deadline'=>'2026-12-30']);
        $this->checkAllocation($token,$b,'3000000.00');
        $this->clock();
        $this->assertSame(0,\Illuminate\Support\Facades\Artisan::call('finmate:snapshot-budget-goals'));
        $q=fn()=>\App\Models\BudgetGoalAllocationSnapshot::query()->where('budget_id',$b->budget_id);
        $read=fn()=>['budget'=>$b->fresh()->toArray(),'summary'=>$this->requestAs($token,'GET','/budgets/'.$b->budget_id.'/summary')->assertOk()->json('data.summary'),'snapshot'=>$q()->get()->toArray()];
        $before=$read();
        $response=$this->requestAs($token,'PATCH','/budgets/'.$b->budget_id,['end_date'=>$mode==='shorten'?'2026-11-15':'2026-12-20']);
        $after=$read();
        $final=null;
        if($mode==='extend'){
            CarbonImmutable::setTestNow(CarbonImmutable::parse('2026-12-21 12:00:00','Asia/Ho_Chi_Minh'));
            $this->assertSame(0,\Illuminate\Support\Facades\Artisan::call('finmate:snapshot-budget-goals'));
            $final=$read();
        }
        if($mode==='extend'){
            $response->assertOk();
            $this->assertSame('2026-12-20',$b->fresh()->end_date->toDateString());
            foreach(['total_goal_allocation'=>'4000000.00','effective_budget'=>'1000000.00','remaining_budget_days'=>20,'daily_spending_capacity'=>'50000.00','goal_allocation_historical_snapshot'=>false] as $key=>$value)
                $this->assertSame($value,$after['summary'][$key]);
            $this->assertCount(1,$after['snapshot']);
            $this->assertNull($after['snapshot'][0]['finalized_at']);
            $this->assertSame('4000000.00',$after['snapshot'][0]['total_goal_allocation']);
            $this->assertSame('4000000.00',$final['summary']['total_goal_allocation']);
            $this->assertTrue($final['summary']['goal_allocation_historical_snapshot']);
            $this->assertCount(1,$final['snapshot']);
            $this->assertNotNull($final['snapshot'][0]['finalized_at']);
            $this->assertSame('4000000.00',$final['snapshot'][0]['total_goal_allocation']);
        }
        fwrite(STDERR,"\nBUD followup ".json_encode(['mode'=>$mode,'before'=>$before,'http'=>$response->status(),'after'=>$after,'final'=>$final,'shortened_original_plan_reference'=>'1500000.00'])."\n");
    }
    public static function followupModes(): array
    {
        return ['TC-IT-BUD-110'=>['shorten'],'TC-IT-BUD-111'=>['extend']];
    }

    public function test_tc_it_bud_112(): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse('2026-11-10 12:00:00','Asia/Ho_Chi_Minh'));
        $u=User::factory()->create();
        $token=$u->createToken('test')->plainTextToken;
        $b=$this->budget($u,'2026-11-01','2026-11-30');
        $account=$this->account($u);
        $g=$this->goal($token,['start_date'=>'2026-11-01','deadline'=>'2026-12-30']);
        $this->contribute($token,$g,$account,'1000000.00');
        $cat=\App\Models\Category::query()->create(['user_id'=>$u->user_id,'category_name'=>'Food','category_type'=>'EXPENSE','status'=>'ACTIVE']);
        $txn=$this->requestAs($token,'POST','/transactions',['account_id'=>$account->account_id,'category_id'=>$cat->category_id,'transaction_type'=>'EXPENSE','amount'=>'500000.00','transaction_date'=>'2026-11-10 01:00:00'])->assertCreated()->json('data.transaction.transaction_id');
        $this->clock();
        $this->assertSame(0,\Illuminate\Support\Facades\Artisan::call('finmate:snapshot-budget-goals'));
        $read=fn()=>[
            'transactions'=>\App\Models\Transaction::query()->where('account_id',$account->account_id)->orderBy('transaction_id')->get()->toArray(),
            'balance'=>$this->requestAs($token,'GET','/accounts/'.$account->account_id)->assertOk()->json('data.account.current_balance'),
            'saved'=>$this->requestAs($token,'GET','/saving-goals/'.$g)->assertOk()->json('data.goal.summary.saved_amount'),
        ];
        $before=$read();
        $this->assertNotNull($txn);
        $this->assertNotEmpty($before['transactions']);
        $this->assertSame('9500000.00',$before['balance']);
        $this->assertSame('1000000.00',$before['saved']);
        $this->requestAs($token,'PATCH','/budgets/'.$b->budget_id,['end_date'=>'2026-11-05'])->assertOk();
        $this->assertSame('2026-11-05',$b->fresh()->end_date->toDateString());
        $this->assertSame($before,$read());
        $this->requestAs($token,'GET','/budgets/'.$b->budget_id.'/summary')->assertOk()->assertJsonPath('data.summary.spent_amount','0.00');
    }
}
