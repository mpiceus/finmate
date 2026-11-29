<?php

namespace App\Models;

use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class RecurringOccurrence extends Model
{
    protected $primaryKey = 'occurrence_id';

    protected $fillable = [
        'schedule_id', 'occurrence_date', 'status', 'suppression_reason', 'schedule_revision',
        'snapshot_name', 'snapshot_type', 'snapshot_amount', 'snapshot_account_id', 'snapshot_category_id',
    ];

    protected function casts(): array
    {
        return [
            'occurrence_date' => 'date',
            'snapshot_amount' => 'decimal:2',
            'schedule_revision' => 'integer',
        ];
    }

    public function schedule(): BelongsTo
    {
        return $this->belongsTo(RecurringSchedule::class, 'schedule_id', 'schedule_id');
    }

    public function transactions(): HasMany
    {
        return $this->hasMany(Transaction::class, 'recurring_occurrence_id', 'occurrence_id');
    }

    public function displayState(?CarbonImmutable $today = null): string
    {
        if ($this->status !== 'PENDING') {
            return $this->status;
        }

        $today ??= CarbonImmutable::now(config('finmate.business_timezone'))->startOfDay();
        $date = CarbonImmutable::parse($this->occurrence_date->toDateString(), config('finmate.business_timezone'));

        return match (true) {
            $date->greaterThan($today) => 'UPCOMING',
            $date->equalTo($today) => 'DUE',
            default => 'OVERDUE',
        };
    }
}
