<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class RecurringSchedule extends Model
{
    protected $primaryKey = 'schedule_id';

    public $timestamps = false;

    protected $fillable = [
        'account_id', 'category_id', 'name', 'transaction_type', 'amount', 'frequency',
        'start_date', 'end_date', 'next_occurrence', 'status', 'revision',
    ];

    protected function casts(): array
    {
        return [
            'amount' => 'decimal:2',
            'start_date' => 'date',
            'end_date' => 'date',
            'next_occurrence' => 'date',
            'revision' => 'integer',
        ];
    }

    public function account(): BelongsTo
    {
        return $this->belongsTo(Account::class, 'account_id', 'account_id');
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class, 'category_id', 'category_id');
    }

    public function occurrences(): HasMany
    {
        return $this->hasMany(RecurringOccurrence::class, 'schedule_id', 'schedule_id');
    }

    public function pauses(): HasMany
    {
        return $this->hasMany(RecurringSchedulePause::class, 'schedule_id', 'schedule_id');
    }
}
