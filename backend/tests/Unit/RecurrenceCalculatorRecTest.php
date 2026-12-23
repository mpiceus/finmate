<?php

namespace Tests\Unit;

use App\Services\RecurrenceCalculator;
use Carbon\CarbonImmutable;
use InvalidArgumentException;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

class RecurrenceCalculatorRecTest extends TestCase
{
    private static function date(string $value): CarbonImmutable
    {
        return CarbonImmutable::parse($value, 'Asia/Ho_Chi_Minh')->startOfDay();
    }

    #[DataProvider('nextDates')]
    public function test_next_on_or_after(string $frequency, string $anchor, string $from, string $expected): void
    {
        $actual = (new RecurrenceCalculator)->nextOnOrAfter(self::date($anchor), $frequency, self::date($from));
        self::assertSame($expected, $actual->toDateString());
    }

    public static function nextDates(): array
    {
        return [
            'TC-UT-REC-001' => ['DAILY', '2026-01-01', '2026-01-05', '2026-01-05'],
            'TC-UT-REC-002' => ['WEEKLY', '2026-01-01', '2026-01-08', '2026-01-08'],
            'TC-UT-REC-003' => ['WEEKLY', '2026-01-01', '2026-01-07', '2026-01-08'],
            'TC-UT-REC-005' => ['MONTHLY', '2026-01-15', '2026-02-15', '2026-02-15'],
            'TC-UT-REC-007' => ['MONTHLY', '2026-01-15', '2026-02-16', '2026-03-15'],
            'TC-UT-REC-008' => ['YEARLY', '2026-06-15', '2027-06-15', '2027-06-15'],
            'TC-UT-REC-010' => ['DAILY', '2026-01-01', '2025-12-31', '2026-01-01'],
            'TC-UT-REC-012' => ['MONTHLY', '2026-01-31', '2026-02-01', '2026-02-28'],
            'TC-UT-REC-013' => ['MONTHLY', '2026-01-31', '2026-03-01', '2026-03-31'],
            'TC-UT-REC-014' => ['MONTHLY', '2026-01-31', '2026-04-01', '2026-04-30'],
            'TC-UT-REC-015' => ['MONTHLY', '2028-01-31', '2028-02-01', '2028-02-29'],
            'TC-UT-REC-016' => ['YEARLY', '2024-02-29', '2025-01-01', '2025-02-28'],
            'TC-UT-REC-017' => ['YEARLY', '2024-02-29', '2028-01-01', '2028-02-29'],
        ];
    }

    public function test_TC_UT_REC_020(): void
    {
        $actual = (new RecurrenceCalculator)->nextAfter(self::date('2026-01-31'), 'MONTHLY', self::date('2026-02-28'));
        self::assertSame('2026-03-31', $actual->toDateString());
    }

    public function test_TC_UT_REC_024(): void
    {
        $actual = (new RecurrenceCalculator)->datesBetween(self::date('2026-01-01'), 'DAILY', self::date('2026-01-01'), self::date('2026-01-05'), self::date('2026-01-03'));
        self::assertSame(['2026-01-01', '2026-01-02', '2026-01-03'], array_map(fn (CarbonImmutable $date) => $date->toDateString(), $actual));
    }

    public function test_TC_UT_REC_027(): void
    {
        $actual = (new RecurrenceCalculator)->datesBetween(self::date('2026-01-31'), 'MONTHLY', self::date('2026-01-31'), self::date('2026-05-31'));
        self::assertSame(['2026-01-31', '2026-02-28', '2026-03-31', '2026-04-30', '2026-05-31'], array_map(fn (CarbonImmutable $date) => $date->toDateString(), $actual));
    }

    // Characterization only: observations are not business-contract assertions.
    #[DataProvider('unsupportedFrequencyDates')]
    public function test_characterization_unsupported_frequency(string $from): void
    {
        try {
            $actual = (new RecurrenceCalculator)->nextOnOrAfter(self::date('2026-01-01'), 'HOURLY', self::date($from));
            fwrite(STDERR, "\nREC characterization from={$from}: returned ".$actual->toDateString()."\n");
        } catch (InvalidArgumentException $exception) {
            fwrite(STDERR, "\nREC characterization from={$from}: ".get_class($exception).": ".$exception->getMessage()."\n");
        }
        self::markTestIncomplete('Characterization only; consult execution log, no contractual oracle.');
    }

    public static function unsupportedFrequencyDates(): array
    {
        return [
            'TC-UT-REC-029' => ['2025-12-31'],
            'TC-UT-REC-030' => ['2026-01-02'],
        ];
    }
}
