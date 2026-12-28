<?php
namespace Tests\Feature;
use App\Models\{Account,Category,GoalContribution,SavingGoal,Transaction,User};
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\DB;
use Symfony\Component\Process\Process;
use Tests\TestCase;

class SavingGoalConcurrencyTest extends TestCase
{
    private function race(string $token,array $requests): array
    {
        $dir=sys_get_temp_dir().'/sav-'.bin2hex(random_bytes(8));
        mkdir($dir);
        $workers=[];
        try {
            foreach ($requests as $i=>[$uri,$payload]) {
                $p=new Process([PHP_BINARY,base_path('tests/Support/sav-race-worker.php'),$dir,(string)$i,$token,$uri,json_encode($payload)],base_path(),null,null,30);
                $p->start();
                $workers[]=$p;
            }
            $until=microtime(true)+15;
            while (!is_file($dir.'/ready0') || !is_file($dir.'/ready1')) {
                if (microtime(true)>$until) $this->fail('Workers did not reach barrier');
                usleep(10000);
            }
            touch($dir.'/go');
            $results=[];
            foreach ($workers as $p) {
                $p->wait();
                $this->assertTrue($p->isSuccessful(),$p->getErrorOutput());
                $results[]=json_decode($p->getOutput(),true,512,JSON_THROW_ON_ERROR);
            }
            $this->assertLessThan(min(array_column($results,'end')),max(array_column($results,'start')),'Request execution intervals must overlap');
            return $results;
        } finally {
            foreach ($workers as $p) if ($p->isRunning()) $p->stop();
            foreach (glob($dir.'/*') as $file) unlink($file);
            rmdir($dir);
        }
    }
    public function test_tc_it_sav_013_same_goal_concurrent_contributions(): void
    {
        [$u,$t]=$this->userWithToken();
        $a=$this->account($u,'2000.00');
        $g=$this->createGoal($t);
        $req=["/api/v1/saving-goals/$g/contributions",['account_id'=>$a->account_id,'amount'=>'600.00']];
        $this->assertOneSuccess($this->race($t,[$req,$req]));
        $this->assertSame(1,GoalContribution::query()->where('goal_id',$g)->count());
        $this->assertSame('600.00',GoalContribution::query()->where('goal_id',$g)->value('amount'));
        $this->assertReservation($t,$a,'2000.00','600.00','1400.00');
    }
    public function test_tc_it_sav_014_two_goals_compete_for_balance(): void
    {
        [$u,$t]=$this->userWithToken();
        $a=$this->account($u,'1000.00');
        $g=$this->createGoal($t,['name'=>'G1']);
        $h=$this->createGoal($t,['name'=>'G2']);
        $payload=['account_id'=>$a->account_id,'amount'=>'600.00'];
        $this->assertOneSuccess($this->race($t,[["/api/v1/saving-goals/$g/contributions",$payload],["/api/v1/saving-goals/$h/contributions",$payload]]));
        $this->assertSame(1,GoalContribution::query()->whereIn('goal_id',[$g,$h])->count());
        $this->assertReservation($t,$a,'1000.00','600.00','400.00');
        $this->assertSame('600.00',GoalContribution::query()->whereIn('goal_id',[$g,$h])->sole()->amount);
    }
    public function test_tc_it_sav_018_concurrent_releases(): void
    {
        [$u,$t]=$this->userWithToken();
        $a=$this->account($u,'1000.00');
        $g=$this->createGoal($t);
        $id=$this->contribute($t,$g,$a,'500.00')->assertCreated()->json('data.contribution.contribution_id');
        $req=["/api/v1/saving-goals/$g/contributions/$id/releases",['amount'=>'300.00']];
        $this->assertOneSuccess($this->race($t,[$req,$req]));
        $this->assertSame(2,GoalContribution::query()->where('goal_id',$g)->count());
        $this->assertReservation($t,$a,'1000.00','200.00','800.00');
        $release=GoalContribution::query()->where('goal_id',$g)->where('entry_type','RELEASE')->sole();
        $this->assertSame('300.00',$release->amount);
        $this->assertEquals($id,$release->source_contribution_id);
    }
    public function test_tc_it_sav_030_concurrent_completion(): void
    {
        [$u,$t]=$this->userWithToken();
        $a=$this->account($u,'1500.00');
        $c=$this->category($u);
        $g=$this->createGoal($t);
        $this->contribute($t,$g,$a,'1000.00')->assertCreated();
        $req=["/api/v1/saving-goals/$g/completion",['expenses'=>[['account_id'=>$a->account_id,'category_id'=>$c->category_id,'amount'=>'700.00']]]];
        $results=$this->race($t,[$req,$req]);
        $statuses=array_column($results,'status');sort($statuses);
        $this->assertSame([200,201],$statuses);
        $this->assertSame(1,Transaction::query()->where('saving_goal_id',$g)->count());
        $this->assertSame(2,GoalContribution::query()->where('goal_id',$g)->count());
        $this->assertDatabaseHas('saving_goals',['goal_id'=>$g,'status'=>'COMPLETED']);
        $this->assertReservation($t,$a,'800.00','0.00','800.00');
        $txn=Transaction::query()->where('saving_goal_id',$g)->sole();
        $this->assertSame('700.00',$txn->amount);
        foreach ($results as $result) {
            $this->assertEquals($txn->transaction_id,$result['body']['data']['transactions'][0]['transaction_id']);
        }
    }
    private function assertReservation(string $token, Account $account, string $current, string $reserved, string $available): void
    {
        $this->app['auth']->forgetGuards();
        $rows=collect($this->withToken($token)->getJson('/api/v1/saving-goals/reservations')->assertOk()->json('data.accounts'))->keyBy('account_id');
        $row=$rows[$account->account_id];
        $this->assertSame($current,$row['current_balance']);
        $this->assertSame($reserved,$row['reserved_balance']);
        $this->assertSame($available,$row['available_balance']);
    }
    private function assertOneSuccess(array $results): void
    {
        $statuses=array_column($results,'status');sort($statuses);
        $this->assertSame([201,409],$statuses,json_encode($results));
    }
    private function goalPayload(array $overrides = []): array
    {
        return array_merge(['name' => 'Laptop', 'target_amount' => '1000.00', 'start_date' => '2026-01-01', 'deadline' => '2027-01-01'], $overrides);
    }

    private function createGoal(string $token, array $overrides = []): int
    {
        $this->app['auth']->forgetGuards();

        return $this->withToken($token)->postJson('/api/v1/saving-goals', $this->goalPayload($overrides))->assertCreated()->json('data.goal.goal_id');
    }

    private function contribute(string $token, int $goal, Account $account, string $amount)
    {
        $this->app['auth']->forgetGuards();

        return $this->withToken($token)->postJson("/api/v1/saving-goals/{$goal}/contributions", ['account_id' => $account->account_id, 'amount' => $amount]);
    }

    private function userWithToken(): array
    {
        $user = User::factory()->create();

        return [$user, $user->createToken('test')->plainTextToken];
    }

    private function account(User $user, string $balance): Account
    {
        return Account::query()->create(['user_id' => $user->user_id, 'account_name' => fake()->unique()->word(), 'account_type' => 'REGULAR', 'bank_name' => 'Bank', 'bank_account_number' => fake()->unique()->numerify('########'), 'initial_balance' => $balance, 'status' => 'ACTIVE']);
    }

    private function category(User $user): Category
    {
        return Category::query()->create(['user_id' => $user->user_id, 'category_name' => fake()->unique()->word(), 'category_type' => 'EXPENSE', 'status' => 'ACTIVE']);
    }

    private function travelToLocal(string $date): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse($date.' 12:00:00', config('finmate.business_timezone')));
    }
}
