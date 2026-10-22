<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Transaction extends Model
{
    protected $primaryKey = 'transaction_id';

    public $timestamps = false;

    protected $fillable = [
        'account_id', 'category_id', 'schedule_id', 'transaction_type', 'amount',
        'transaction_date', 'note', 'location', 'image', 'destination_account_id', 'status',
    ];

    protected function casts(): array
    {
        return ['amount' => 'decimal:2', 'transaction_date' => 'datetime'];
    }
}
