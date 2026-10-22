<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Account extends Model
{
    protected $primaryKey = 'account_id';

    public $timestamps = false;

    protected $fillable = [
        'user_id',
        'account_name',
        'account_type',
        'bank_name',
        'bank_account_number',
        'initial_balance',
        'status',
    ];

    protected function casts(): array
    {
        return ['initial_balance' => 'decimal:2', 'created_at' => 'datetime'];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id', 'user_id');
    }
}
