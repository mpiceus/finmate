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

class BudgetSecurityCasesTest extends TestCase
{
    use DatabaseTransactions;

    private function payload(): array
    {
        return ['name'=>'December','limit_amount'=>'5000000.00','start_date'=>'2026-12-01','end_date'=>'2026-12-31'];
    }

    private function budget(User $user, string $status='ACTIVE'): Budget
    {
        return Budget::query()->create([...$this->payload(),'user_id'=>$user->user_id,'status'=>$status,'alert_threshold'=>'80.00']);
    }

    private function state(): array
    {
        return Budget::query()->orderBy('budget_id')->get()->toArray();
    }

    #[DataProvider('statuses')]
    public function test_status(string $initial, string $next, bool $overlap, int $expected): void
    {
        $user = User::factory()->create();
        $budget = $this->budget($user,$initial);
        if ($overlap) $this->budget($user);
        $before = $this->state();
        $response = $this->withToken($user->createToken('test')->plainTextToken)->patchJson('/api/v1/budgets/'.$budget->budget_id,['status'=>$next])->assertStatus($expected);
        if ($expected === 200) {
            $this->assertSame($next,$budget->refresh()->status);
            $response->assertJsonPath('data.budget.status',$next);
        } else {
            if ($expected === 422) $response->assertJsonValidationErrors('status');
            $this->assertSame($before,$this->state());
        }
    }

    public static function statuses(): array
    {
        return [
            'TC-IT-BUD-044'=>['ACTIVE','INACTIVE',false,200],
            'TC-IT-BUD-045'=>['INACTIVE','ACTIVE',false,200],
            'TC-IT-BUD-046'=>['INACTIVE','ACTIVE',true,409],
            'TC-IT-BUD-047'=>['ACTIVE','INVALID',false,422],
        ];
    }

    public function test_tc_it_bud_048(): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse('2026-12-22 12:00:00','Asia/Ho_Chi_Minh'));
        try {
            $user = User::factory()->create();
            $budget = $this->budget($user);
            $account = Account::query()->create(['user_id'=>$user->user_id,'account_name'=>'Cash','account_type'=>'REGULAR','bank_name'=>'Bank','bank_account_number'=>fake()->unique()->numerify('########'),'initial_balance'=>'10000000.00','status'=>'ACTIVE']);
            $category = Category::query()->create(['user_id'=>$user->user_id,'category_name'=>'Food','category_type'=>'EXPENSE','status'=>'ACTIVE']);
            $transaction = Transaction::query()->create(['account_id'=>$account->account_id,'category_id'=>$category->category_id,'transaction_type'=>'EXPENSE','amount'=>'2000000.00','transaction_date'=>'2026-12-10 05:00:00','status'=>'COMPLETED']);
            $before = $transaction->refresh()->getAttributes();
            $token = $user->createToken('test')->plainTextToken;
            $this->withToken($token)->deleteJson('/api/v1/budgets/'.$budget->budget_id)->assertNoContent();
            $this->assertSame('INACTIVE',$budget->refresh()->status);
            $this->assertSame($before,$transaction->refresh()->getAttributes());
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->getJson('/api/v1/budgets/'.$budget->budget_id.'/summary')->assertOk()->assertJsonPath('data.summary.spent_amount','2000000.00');
            $this->assertSame('8000000.00',bcsub((string)$account->refresh()->initial_balance,(string)Transaction::query()->where('account_id',$account->account_id)->where('status','COMPLETED')->where('transaction_type','EXPENSE')->sum('amount'),2));
        } finally { CarbonImmutable::setTestNow(); }
    }

    #[DataProvider('protectedFields')]
    public function test_protected(string $field, mixed $value, bool $patch): void
    {
        $a = User::factory()->create();
        $b = User::factory()->create();
        $budget = $patch ? $this->budget($a) : null;
        if ($field === 'user_id') $value = $b->user_id;
        $before = $this->state();
        $transactions = Transaction::query()->orderBy('transaction_id')->get()->toArray();
        $this->withToken($a->createToken('test')->plainTextToken);
        $response = $patch
            ? $this->patchJson('/api/v1/budgets/'.$budget->budget_id,[$field=>$value])
            : $this->postJson('/api/v1/budgets',[...$this->payload(),$field=>$value]);
        $response->assertUnprocessable()->assertJsonValidationErrors($field);
        $this->assertSame($before,$this->state());
        $this->assertSame($transactions,Transaction::query()->orderBy('transaction_id')->get()->toArray());
    }

    public static function protectedFields(): array
    {
        return [
            'TC-IT-BUD-049'=>['user_id',null,false],
            'TC-IT-BUD-050'=>['budget_id',999999,false],
            'TC-IT-BUD-051'=>['status','INACTIVE',false],
            'TC-IT-BUD-052'=>['spent_amount','1000000',false],
            'TC-IT-BUD-053'=>['spent_amount',null,false],
            'TC-IT-BUD-054'=>['spent_amount',null,true],
        ];
    }

    #[DataProvider('authCases')]
    public function test_auth(string $mode): void
    {
        if ($mode === 'invalid') $this->withToken('invalid-token');
        if ($mode === 'revoked') {
            $user = User::factory()->create();
            $token = $user->createToken('test');
            $token->accessToken->delete();
            $this->withToken($token->plainTextToken);
        }
        $this->getJson('/api/v1/budgets')->assertUnauthorized();
    }

    public static function authCases(): array
    {
        return ['TC-IT-BUD-055'=>['missing'],'TC-IT-BUD-056'=>['invalid'],'TC-IT-BUD-057'=>['revoked']];
    }

    #[DataProvider('ownership')]
    public function test_ownership(string $method, string $suffix): void
    {
        $a = User::factory()->create();
        $b = User::factory()->create();
        $budget = $this->budget($b);
        $before = $this->state();
        $this->withToken($a->createToken('test')->plainTextToken)->json($method,'/api/v1/budgets/'.$budget->budget_id.$suffix,$method === 'PATCH' ? ['name'=>'Hack'] : [])->assertNotFound();
        $this->assertSame($before,$this->state());
    }

    public static function ownership(): array
    {
        return ['TC-IT-BUD-058'=>['GET',''],'TC-IT-BUD-059'=>['GET','/summary'],'TC-IT-BUD-060'=>['PATCH',''],'TC-IT-BUD-061'=>['DELETE','']];
    }
}
