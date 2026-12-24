<?php

namespace Tests\Unit;

use App\Services\ActualTransactionReportService;
use Carbon\CarbonImmutable;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

class RptPeriodTest extends TestCase
{
    protected function tearDown(): void
    {
        CarbonImmutable::setTestNow();
        parent::tearDown();
    }

    public static function periods(): array
    {
        return [
            'TC-UT-RPT-001' => [[], '01 00:00:00.000000', '10 23:59:59.999999', '10 12:00:00.000000'],
            'TC-UT-RPT-002' => [['date_from'=>'2026-11-05','date_to'=>'2026-11-05'], '05 00:00:00.000000', '05 23:59:59.999999', '05 23:59:59.999999'],
            'TC-UT-RPT-003' => [['date_from'=>'2026-11-01','date_to'=>'2026-11-09'], '01 00:00:00.000000', '09 23:59:59.999999', '09 23:59:59.999999'],
            'TC-UT-RPT-004' => [['date_from'=>'2026-11-01','date_to'=>'2026-11-11'], '01 00:00:00.000000', '11 23:59:59.999999', '10 12:00:00.000000'],
            'TC-UT-RPT-005' => [['date_from'=>'2026-11-05'], '05 00:00:00.000000', '10 23:59:59.999999', '10 12:00:00.000000'],
            'TC-UT-RPT-006' => [['date_to'=>'2026-11-05'], '01 00:00:00.000000', '05 23:59:59.999999', '05 23:59:59.999999'],
        ];
    }

    #[DataProvider('periods')]
    public function test_period(array $filters, string $from, string $to, string $actual): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse('2026-11-10 12:00:00', 'Asia/Ho_Chi_Minh'));
        $period = (new ActualTransactionReportService())->period($filters);
        $this->assertSame('Asia/Ho_Chi_Minh', $period['timezone']);
        foreach (['from'=>$from,'to'=>$to,'actual_to'=>$actual] as $key=>$expected) {
            $this->assertSame('2026-11-'.$expected, $period[$key]->format('Y-m-d H:i:s.u'));
            $this->assertSame('Asia/Ho_Chi_Minh', $period[$key]->getTimezone()->getName());
        }
    }
}
