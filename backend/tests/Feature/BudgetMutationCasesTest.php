<?php

namespace Tests\Feature;

use App\Models\Budget;
use App\Models\User;
use App\Models\Account;
use App\Models\Category;
use App\Models\Transaction;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

class BudgetMutationCasesTest extends TestCase
{
    use DatabaseTransactions;

    private function fixture(User $user, array $overrides = []): Budget
    {
        return Budget::query()->create(array_replace([
            'user_id'=>$user->user_id,'name'=>'Ngân sách tháng 12','limit_amount'=>'5000000.00',
            'start_date'=>'2026-12-01','end_date'=>'2026-12-31','alert_threshold'=>'80.00','status'=>'ACTIVE',
        ], $overrides));
    }

    #[DataProvider('overlaps')]
    public function test_overlap(string $start, string $end, string $status, bool $other, int $expected): void
    {
        $a = User::factory()->create();
        $this->fixture($a,['start_date'=>'2026-12-10','end_date'=>'2026-12-20','status'=>$status]);
        $actor = $other ? User::factory()->create() : $a;
        $before = Budget::query()->orderBy('budget_id')->get()->toArray();
        $response = $this->withToken($actor->createToken('test')->plainTextToken)->postJson('/api/v1/budgets',[
            'name'=>'New','limit_amount'=>'5000000.00','start_date'=>$start,'end_date'=>$end,
        ])->assertStatus($expected);
        if ($expected === 409) {
            $this->assertSame($before,Budget::query()->orderBy('budget_id')->get()->toArray());
        } else {
            $id = $response->json('data.budget.budget_id');
            $this->assertDatabaseHas('budgets',['budget_id'=>$id,'user_id'=>$actor->user_id,'status'=>'ACTIVE','start_date'=>$start,'end_date'=>$end]);
            $this->assertSame(count($before)+1,Budget::query()->count());
        }
    }

    public static function overlaps(): array
    {
        return [
            'TC-IT-BUD-027'=>['2026-12-10','2026-12-20','ACTIVE',false,409],
            'TC-IT-BUD-028'=>['2026-12-12','2026-12-18','ACTIVE',false,409],
            'TC-IT-BUD-029'=>['2026-12-05','2026-12-15','ACTIVE',false,409],
            'TC-IT-BUD-030'=>['2026-12-20','2026-12-25','ACTIVE',false,409],
            'TC-IT-BUD-031'=>['2026-12-21','2026-12-31','ACTIVE',false,201],
            'TC-IT-BUD-032'=>['2026-12-10','2026-12-20','ACTIVE',true,201],
            'TC-IT-BUD-033'=>['2026-12-10','2026-12-20','INACTIVE',false,201],
        ];
    }

    #[DataProvider('updates')]
    public function test_update(array $patch, array $expenses, array $summary, int $status, ?string $error, bool $overlap): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse('2026-12-30 12:00:00','Asia/Ho_Chi_Minh'));
        try {
            $user = User::factory()->create();
            $budget = $this->fixture($user,$overlap ? ['end_date'=>'2026-12-10'] : []);
            if ($overlap) {
                $this->fixture($user,['start_date'=>'2026-12-20']);
            }
            if ($expenses !== []) {
                $account = Account::query()->create(['user_id'=>$user->user_id,'account_name'=>'Cash','account_type'=>'REGULAR','bank_name'=>'Bank','bank_account_number'=>fake()->unique()->numerify('########'),'initial_balance'=>'10000000.00','status'=>'ACTIVE']);
                $category = Category::query()->create(['user_id'=>$user->user_id,'category_name'=>'Food','category_type'=>'EXPENSE','status'=>'ACTIVE']);
                foreach ($expenses as [$amount,$day]) {
                    Transaction::query()->create(['account_id'=>$account->account_id,'category_id'=>$category->category_id,'transaction_type'=>'EXPENSE','amount'=>$amount,'transaction_date'=>'2026-12-'.$day.' 05:00:00','status'=>'COMPLETED']);
                }
            }
            $before = Budget::query()->orderBy('budget_id')->get()->toArray();
            $response = $this->withToken($user->createToken('test')->plainTextToken)->patchJson('/api/v1/budgets/'.$budget->budget_id,$patch)->assertStatus($status);
            if ($status !== 200) {
                if ($error !== null) $response->assertJsonValidationErrors($error);
                $this->assertSame($before,Budget::query()->orderBy('budget_id')->get()->toArray());
                return;
            }
            $budget->refresh();
            foreach ($patch as $key=>$value) {
                $actual = $budget->$key;
                if (in_array($key,['start_date','end_date'],true)) $actual = $actual->toDateString();
                if (in_array($key,['limit_amount','alert_threshold'],true)) $value = bcadd((string)$value,'0',2);
                $this->assertSame($value,$actual);
            }
            foreach ($summary as $key=>$value) $response->assertJsonPath('data.budget.summary.'.$key,$value);
            $this->assertSame(count($before),Budget::query()->count());
        } finally {
            CarbonImmutable::setTestNow();
        }
    }

    public static function updates(): array
    {
        return [
            'TC-IT-BUD-035'=>[['name'=>'Ngân sách mới'],[],[],200,null,false],
            'TC-IT-BUD-036'=>[['limit_amount'=>'1000000'],[['2000000','10']],['remaining_amount'=>'-1000000.00','usage_percentage'=>'200.00','warning_status'=>'EXCEEDED'],200,null,false],
            'TC-IT-BUD-037'=>[['start_date'=>'2026-12-05','end_date'=>'2026-12-25'],[['500000','02'],['1000000','10'],['500000','28']],['spent_amount'=>'1000000.00'],200,null,false],
            'TC-IT-BUD-038'=>[['name'=>'Ngân sách mới','limit_amount'=>'6000000','alert_threshold'=>'80'],[['2000000','10']],['remaining_amount'=>'4000000.00'],200,null,false],
            'TC-IT-BUD-039'=>[['name'=>str_repeat('A',101)],[],[],422,'name',false],
            'TC-IT-BUD-040'=>[['limit_amount'=>'10000000000000'],[],[],422,'limit_amount',false],
            'TC-IT-BUD-041'=>[['end_date'=>'2026-11-30'],[],[],422,'end_date',false],
            'TC-IT-BUD-042'=>[['start_date'=>'2026-12-20','end_date'=>'2026-12-10'],[],[],422,null,false],
            'TC-IT-BUD-043'=>[['end_date'=>'2026-12-20'],[],[],409,null,true],
        ];
    }
}
