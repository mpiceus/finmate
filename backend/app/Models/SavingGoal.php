<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class SavingGoal extends Model
{
    protected $primaryKey = 'goal_id';

    public $timestamps = false;

    protected $fillable = ['user_id', 'name', 'target_amount', 'start_date', 'deadline', 'description', 'status'];

    protected function casts(): array
    {
        return ['target_amount' => 'decimal:2', 'start_date' => 'date', 'deadline' => 'date'];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id', 'user_id');
    }

    public function contributions(): HasMany
    {
        return $this->hasMany(GoalContribution::class, 'goal_id', 'goal_id');
    }

    public function transactions(): HasMany
    {
        return $this->hasMany(Transaction::class, 'saving_goal_id', 'goal_id');
    }
}
