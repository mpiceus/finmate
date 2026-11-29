<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class RecurringSchedulePause extends Model
{
    protected $primaryKey = 'pause_id';

    protected $fillable = ['schedule_id', 'paused_at', 'resumed_at'];

    protected function casts(): array
    {
        return ['paused_at' => 'date', 'resumed_at' => 'date'];
    }

    public function schedule(): BelongsTo
    {
        return $this->belongsTo(RecurringSchedule::class, 'schedule_id', 'schedule_id');
    }
}
