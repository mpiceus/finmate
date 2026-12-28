<?php

namespace Tests\Unit;

use App\Models\Budget;
use App\Services\ActualTransactionReportService;
use App\Services\BudgetGoalAllocationSnapshotService;
use App\Services\BudgetSummaryService;
use Carbon\CarbonImmutable;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

class BudgetSummaryServiceTest extends TestCase
{
    #[DataProvider('cases')]
    public function test_budget_summary(array $input, array $expected): void
    {
        $input += ['limit' => '10000.00', 'spent' => '0.00', 'allocation' => '0.00',
            'threshold' => '80.00', 'today' => '2026-12-22', 'start' => '2026-12-01', 'end' => '2026-12-31'];
        CarbonImmutable::setTestNow(CarbonImmutable::parse($input['today'].' 12:00:00', 'Asia/Ho_Chi_Minh'));
        try {
            $budget = new Budget;
            // Raw attributes exercise the actual model casts without persisting or querying.
            $budget->setRawAttributes(['user_id' => 1, 'limit_amount' => $input['limit'],
                'alert_threshold' => $input['threshold'], 'start_date' => $input['start'], 'end_date' => $input['end']]);
            $actual = $this->createMock(ActualTransactionReportService::class);
            $actual->expects($this->once())->method('expenseTotal')->willReturn($input['spent']);
            $allocation = $this->createMock(BudgetGoalAllocationSnapshotService::class);
            $allocation->expects($this->once())->method('projection')->with($budget)->willReturn([
                'total_goal_allocation' => $input['allocation'], 'goals' => [], 'historical_snapshot' => false,
            ]);
            $summary = (new BudgetSummaryService($allocation, $actual))->summarize($budget);
            $summary['warning_codes'] = array_column($summary['planning_warnings'], 'code');
            foreach ($expected as $key => $value) {
                $this->assertSame($value, $summary[$key], $key);
            }
        } finally {
            CarbonImmutable::setTestNow();
        }
    }

    public static function cases(): array
    {
        $negative = ['EFFECTIVE_BUDGET_EXCEEDED', 'NEGATIVE_DAILY_SPENDING_CAPACITY'];
        return [
            'TC-UT-BUD-001' => [[], ['remaining_amount'=>'10000.00','usage_percentage'=>'0.00','warning_status'=>'NORMAL']],
            'TC-UT-BUD-002' => [['spent'=>'7999.99'], ['remaining_amount'=>'2000.01','usage_percentage'=>'79.99','warning_status'=>'NORMAL']],
            'TC-UT-BUD-003' => [['spent'=>'8000.00'], ['remaining_amount'=>'2000.00','usage_percentage'=>'80.00','warning_status'=>'WARNING']],
            'TC-UT-BUD-004' => [['spent'=>'10000.00'], ['remaining_amount'=>'0.00','usage_percentage'=>'100.00','warning_status'=>'EXCEEDED']],
            'TC-UT-BUD-005' => [['spent'=>'12000.00'], ['remaining_amount'=>'-2000.00','usage_percentage'=>'120.00','warning_status'=>'EXCEEDED']],
            'TC-UT-BUD-006' => [['threshold'=>'0.00'], ['warning_status'=>'WARNING']],
            'TC-UT-BUD-007' => [['allocation'=>'3000.00','spent'=>'2000.00'], ['effective_budget'=>'7000.00','remaining_effective_budget'=>'5000.00','daily_spending_capacity'=>'500.00']],
            'TC-UT-BUD-008' => [['allocation'=>'3000.00','spent'=>'7000.00'], ['remaining_effective_budget'=>'0.00','daily_spending_capacity'=>'0.00','warning_codes'=>[]]],
            'TC-UT-BUD-009' => [['allocation'=>'3000.00','spent'=>'8000.00'], ['remaining_effective_budget'=>'-1000.00','daily_spending_capacity'=>'-100.00','warning_codes'=>$negative]],
            'TC-UT-BUD-010' => [['allocation'=>'12000.00'], ['effective_budget'=>'-2000.00','daily_spending_capacity'=>'-200.00','warning_codes'=>['GOAL_ALLOCATION_EXCEEDS_BUDGET', ...$negative]]],
            'TC-UT-BUD-011' => [['limit'=>'400.00','today'=>'2026-01-30','start'=>'2026-01-30','end'=>'2026-02-02'], ['remaining_budget_days'=>4,'daily_spending_capacity'=>'100.00']],
            'TC-UT-BUD-012' => [['limit'=>'300.00','today'=>'2028-02-28','start'=>'2028-02-28','end'=>'2028-03-01'], ['remaining_budget_days'=>3,'daily_spending_capacity'=>'100.00']],
            'TC-UT-BUD-013' => [['spent'=>'9899.99','today'=>'2026-12-30'], ['remaining_effective_budget'=>'100.01','remaining_budget_days'=>2,'daily_spending_capacity'=>'50.01']],
            'TC-UT-BUD-014' => [['spent'=>'10100.01','today'=>'2026-12-30'], ['remaining_effective_budget'=>'-100.01','remaining_budget_days'=>2,'daily_spending_capacity'=>'-50.01']],
            'TC-UT-BUD-015' => [['spent'=>'9900.00','today'=>'2026-12-29'], ['remaining_effective_budget'=>'100.00','remaining_budget_days'=>3,'daily_spending_capacity'=>'33.33']],
        ];
    }
}
