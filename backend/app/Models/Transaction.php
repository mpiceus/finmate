<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Transaction extends Model
{
    protected $primaryKey = 'transaction_id';

    public $timestamps = false;

    protected $fillable = [
        'account_id', 'category_id', 'schedule_id', 'recurring_occurrence_id', 'saving_goal_id', 'transaction_type', 'amount',
        'transaction_date', 'note', 'location', 'image', 'destination_account_id', 'status',
    ];

    protected function casts(): array
    {
        return ['amount' => 'decimal:2', 'transaction_date' => 'datetime'];
    }

    public function occurrence(): BelongsTo
    {
        return $this->belongsTo(RecurringOccurrence::class, 'recurring_occurrence_id', 'occurrence_id');
    }
}
