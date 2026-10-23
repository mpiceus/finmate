<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Budget extends Model
{
    protected $primaryKey = 'budget_id';

    public $timestamps = false;

    protected $fillable = [
        'user_id', 'name', 'limit_amount', 'start_date', 'end_date', 'alert_threshold', 'status',
    ];

    protected function casts(): array
    {
        return [
            'limit_amount' => 'decimal:2',
            'alert_threshold' => 'decimal:2',
            'start_date' => 'date',
            'end_date' => 'date',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id', 'user_id');
    }
}
