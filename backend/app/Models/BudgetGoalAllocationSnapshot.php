<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class BudgetGoalAllocationSnapshot extends Model
{
    protected $primaryKey = 'budget_id';

    public $incrementing = false;

    public $timestamps = false;

    protected $fillable = ['budget_id', 'total_goal_allocation', 'goal_allocations', 'calculated_at', 'finalized_at'];

    protected function casts(): array
    {
        return ['total_goal_allocation' => 'decimal:2', 'goal_allocations' => 'array', 'calculated_at' => 'datetime', 'finalized_at' => 'datetime'];
    }
}
