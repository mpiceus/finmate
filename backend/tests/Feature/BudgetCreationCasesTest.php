<?php

namespace Tests\Feature;

use App\Models\Budget;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

class BudgetCreationCasesTest extends TestCase
{
    use DatabaseTransactions;

    #[DataProvider('cases')]
    public function test_create_budget(array $changes, ?string $missing, ?string $error): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse('2026-12-22 12:00:00', 'Asia/Ho_Chi_Minh'));
        try {
            $user = User::factory()->create();
            $token = $user->createToken('bud-test')->plainTextToken;
            $payload = array_replace(['name'=>'Ngân sách tháng 12','limit_amount'=>'5000000.00',
                'start_date'=>'2026-12-01','end_date'=>'2026-12-31'], $changes);
            if ($missing !== null) {
                unset($payload[$missing]);
            }
            $before = Budget::query()->orderBy('budget_id')->get()->toArray();
            $response = $this->withToken($token)->postJson('/api/v1/budgets', $payload);
            if ($error !== null) {
                $response->assertUnprocessable()->assertJsonValidationErrors($error);
                $this->assertSame($before, Budget::query()->orderBy('budget_id')->get()->toArray());
                return;
            }
            $response->assertCreated()->assertJsonPath('data.budget.status','ACTIVE');
            $id = $response->json('data.budget.budget_id');
            $budget = Budget::query()->findOrFail($id);
            $this->assertSame(count($before)+1, Budget::query()->count());
            $this->assertSame($user->user_id, $budget->user_id);
            $this->assertSame('ACTIVE', $budget->status);
            $this->assertSame($payload['name'], $budget->name);
            $this->assertSame(bcadd((string)$payload['limit_amount'],'0',2), $budget->limit_amount);
            $this->assertSame($payload['start_date'], $budget->start_date->toDateString());
            $this->assertSame($payload['end_date'], $budget->end_date->toDateString());
            $this->assertSame(bcadd((string)($payload['alert_threshold'] ?? '80'),'0',2), $budget->alert_threshold);
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->getJson("/api/v1/budgets/{$id}")->assertOk()->assertJsonPath('data.budget.budget_id',$id);
        } finally {
            CarbonImmutable::setTestNow();
        }
    }

    public static function cases(): array
    {
        return [
            'TC-IT-BUD-001' => [[], null, null],
            'TC-IT-BUD-002' => [['end_date'=>'2026-12-01'], null, null],
            'TC-IT-BUD-003' => [['name'=>'A'], null, null],
            'TC-IT-BUD-004' => [['name'=>'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'], null, null],
            'TC-IT-BUD-005' => [['name'=>'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'], null, 'name'],
            'TC-IT-BUD-006' => [[], 'name', 'name'],
            'TC-IT-BUD-007' => [['name'=>''], null, 'name'],
            'TC-IT-BUD-008' => [['limit_amount'=>'0.01'], null, null],
            'TC-IT-BUD-009' => [['limit_amount'=>'9999999999999.99'], null, null],
            'TC-IT-BUD-010' => [['limit_amount'=>'0'], null, 'limit_amount'],
            'TC-IT-BUD-011' => [['limit_amount'=>'-1'], null, 'limit_amount'],
            'TC-IT-BUD-012' => [['limit_amount'=>'0.001'], null, 'limit_amount'],
            'TC-IT-BUD-013' => [['limit_amount'=>'10000000000000'], null, 'limit_amount'],
            'TC-IT-BUD-014' => [[], 'limit_amount', 'limit_amount'],
            'TC-IT-BUD-015' => [[], 'start_date', 'start_date'],
            'TC-IT-BUD-016' => [['start_date'=>'abc'], null, 'start_date'],
            'TC-IT-BUD-017' => [[], 'end_date', 'end_date'],
            'TC-IT-BUD-018' => [['end_date'=>'2026-11-30'], null, 'end_date'],
            'TC-IT-BUD-019' => [['end_date'=>'abc'], null, 'end_date'],
            'TC-IT-BUD-020' => [['alert_threshold'=>'0'], null, null],
            'TC-IT-BUD-021' => [['alert_threshold'=>'100'], null, null],
            'TC-IT-BUD-022' => [['alert_threshold'=>'80.01'], null, null],
            'TC-IT-BUD-023' => [['alert_threshold'=>'-0.01'], null, 'alert_threshold'],
            'TC-IT-BUD-024' => [['alert_threshold'=>'100.01'], null, 'alert_threshold'],
            'TC-IT-BUD-025' => [['alert_threshold'=>'80.001'], null, 'alert_threshold'],
            'TC-IT-BUD-026' => [['alert_threshold'=>null], null, 'alert_threshold'],
        ];
    }
}
