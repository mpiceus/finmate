<?php
namespace Tests\Feature;

use App\Models\{Account,Budget,Category,Transaction,User};
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

class BudgetExpenseCasesTest extends TestCase
{
    use DatabaseTransactions;

    private function clock(string $date): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse($date.' 12:00:00','Asia/Ho_Chi_Minh'));
    }
    protected function tearDown(): void
    {
        CarbonImmutable::setTestNow();
        parent::tearDown();
    }
    private function account(User $user): Account
    {
        return Account::query()->create(['user_id'=>$user->user_id,'account_name'=>fake()->unique()->word(),'account_type'=>'REGULAR','bank_name'=>'Bank','bank_account_number'=>fake()->unique()->numerify('########'),'initial_balance'=>'10000000.00','status'=>'ACTIVE']);
    }
    private function fixture(string $limit='5000000.00'): array
    {
        $user=User::factory()->create();
        $budget=Budget::query()->create(['user_id'=>$user->user_id,'name'=>'December','limit_amount'=>$limit,'start_date'=>'2026-12-01','end_date'=>'2026-12-31','alert_threshold'=>80,'status'=>'ACTIVE']);
        return [$user,$user->createToken('test')->plainTextToken,$budget];
    }
    private function txn(Account $account,string $amount,string $date,string $type='EXPENSE',string $status='COMPLETED'): void
    {
        $category=Category::query()->create(['user_id'=>$account->user_id,'category_name'=>fake()->unique()->word(),'category_type'=>$type,'status'=>'ACTIVE']);
        Transaction::query()->create(['account_id'=>$account->account_id,'category_id'=>$category->category_id,'transaction_type'=>$type,'amount'=>$amount,'transaction_date'=>$date,'status'=>$status]);
    }
    private function summary(string $token,Budget $budget,array $expected): void
    {
        $this->app['auth']->forgetGuards();
        $r=$this->withToken($token)->getJson('/api/v1/budgets/'.$budget->budget_id.'/summary')->assertOk();
        foreach($expected as $key=>$value) $r->assertJsonPath('data.summary.'.$key,$value);
    }
    #[DataProvider('expenses')]
    public function test_expenses(string $date,string $limit,array $rows,array $expected): void
    {
        $this->clock($date);
        [$user,$token,$budget]=$this->fixture($limit);
        $accounts=[$this->account($user),$this->account($user),$this->account(User::factory()->create())];
        foreach($rows as [$index,$amount,$when,$type,$status]) $this->txn($accounts[$index],$amount,$when,$type,$status);
        $this->summary($token,$budget,$expected);
    }
    public static function expenses(): array
    {
        $d='2026-12-10 05:00:00';
        return [
            'TC-IT-BUD-062'=>['2026-12-22','5000000.00',[[0,'300000',$d,'EXPENSE','COMPLETED'],[1,'700000',$d,'EXPENSE','COMPLETED'],[0,'2000000',$d,'INCOME','COMPLETED'],[0,'500000',$d,'EXPENSE','CANCELLED']],['spent_amount'=>'1000000.00']],
            'TC-IT-BUD-063'=>['2026-12-22','5000000.00',[[0,'100000','2026-11-30 16:59:59','EXPENSE','COMPLETED'],[0,'200000','2026-11-30 17:00:00','EXPENSE','COMPLETED']],['spent_amount'=>'200000.00']],
            'TC-IT-BUD-064'=>['2027-01-02','5000000.00',[[0,'300000','2026-12-31 16:59:59','EXPENSE','COMPLETED'],[0,'400000','2026-12-31 17:00:00','EXPENSE','COMPLETED']],['spent_amount'=>'300000.00']],
            'TC-IT-BUD-067'=>['2026-12-22','5000000.00',[[0,'500000','2026-12-25 05:00:00','EXPENSE','COMPLETED']],['spent_amount'=>'0.00','remaining_effective_budget'=>'5000000.00']],
            'TC-IT-BUD-068'=>['2026-12-22','5000000.00',[[2,'1000000',$d,'EXPENSE','COMPLETED']],['spent_amount'=>'0.00']],
            'TC-IT-BUD-072'=>['2026-12-22','10000.00',[[0,'7999.99',$d,'EXPENSE','COMPLETED']],['usage_percentage'=>'79.99','remaining_amount'=>'2000.01','warning_status'=>'NORMAL']],
            'TC-IT-BUD-073'=>['2026-12-22','10000.00',[[0,'8000',$d,'EXPENSE','COMPLETED']],['usage_percentage'=>'80.00','remaining_amount'=>'2000.00','warning_status'=>'WARNING']],
            'TC-IT-BUD-074'=>['2026-12-22','10000.00',[[0,'12000',$d,'EXPENSE','COMPLETED']],['usage_percentage'=>'120.00','remaining_amount'=>'-2000.00','warning_status'=>'EXCEEDED']],
        ];
    }
    public function test_tc_it_bud_070(): void
    {
        $this->clock('2026-12-22');
        [$user,$token,$budget]=$this->fixture();
        $this->txn($this->account($user),'500000','2026-12-25 05:00:00');
        $this->summary($token,$budget,['spent_amount'=>'0.00']);
        $this->clock('2026-12-25');
        $this->summary($token,$budget,['spent_amount'=>'500000.00']);
    }
    public function test_tc_it_bud_075(): void
    {
        $this->clock('2026-12-22');
        [, $token,$budget]=$this->fixture();
        $this->summary($token,$budget,['total_goal_allocation'=>'0.00']);
    }
}
