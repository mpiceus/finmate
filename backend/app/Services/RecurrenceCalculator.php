<?php

namespace App\Services;

use Carbon\CarbonImmutable;
use InvalidArgumentException;

class RecurrenceCalculator
{
    public function nextOnOrAfter(CarbonImmutable $anchor, string $frequency, CarbonImmutable $from): CarbonImmutable
    {
        $anchor = $anchor->startOfDay();
        $from = $from->startOfDay();
        if ($from->lessThanOrEqualTo($anchor)) {
            return $anchor;
        }

        $index = match ($frequency) {
            'DAILY' => (int) ceil($anchor->diffInDays($from)),
            'WEEKLY' => (int) ceil($anchor->diffInDays($from) / 7),
            'MONTHLY' => (($from->year - $anchor->year) * 12) + $from->month - $anchor->month,
            'YEARLY' => $from->year - $anchor->year,
            default => throw new InvalidArgumentException('Unsupported recurrence frequency.'),
        };

        $candidate = $this->atIndex($anchor, $frequency, max(0, $index));

        return $candidate->lessThan($from)
            ? $this->atIndex($anchor, $frequency, max(0, $index) + 1)
            : $candidate;
    }

    public function nextAfter(CarbonImmutable $anchor, string $frequency, CarbonImmutable $date): CarbonImmutable
    {
        return $this->nextOnOrAfter($anchor, $frequency, $date->addDay());
    }

    /** @return list<CarbonImmutable> */
    public function datesBetween(CarbonImmutable $anchor, string $frequency, CarbonImmutable $from, CarbonImmutable $through, ?CarbonImmutable $end = null): array
    {
        $dates = [];
        $current = $this->nextOnOrAfter($anchor, $frequency, $from);
        while ($current->lessThanOrEqualTo($through) && ($end === null || $current->lessThanOrEqualTo($end))) {
            $dates[] = $current;
            $current = $this->nextAfter($anchor, $frequency, $current);
        }

        return $dates;
    }

    private function atIndex(CarbonImmutable $anchor, string $frequency, int $index): CarbonImmutable
    {
        if ($frequency === 'DAILY') {
            return $anchor->addDays($index);
        }
        if ($frequency === 'WEEKLY') {
            return $anchor->addWeeks($index);
        }
        if ($frequency === 'MONTHLY') {
            $first = $anchor->startOfMonth()->addMonths($index);

            return $first->day(min($anchor->day, $first->daysInMonth));
        }
        if ($frequency === 'YEARLY') {
            $year = $anchor->year + $index;
            $first = CarbonImmutable::create($year, $anchor->month, 1, 0, 0, 0, $anchor->timezone);

            return $first->day(min($anchor->day, $first->daysInMonth));
        }

        throw new InvalidArgumentException('Unsupported recurrence frequency.');
    }
}
