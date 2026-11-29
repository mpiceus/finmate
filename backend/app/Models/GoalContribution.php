<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class GoalContribution extends Model
{
    protected $primaryKey = 'contribution_id';

    public $timestamps = false;

    protected $fillable = ['goal_id', 'account_id', 'amount', 'contribution_date', 'note', 'entry_type', 'source_contribution_id'];

    protected function casts(): array
    {
        return ['amount' => 'decimal:2', 'contribution_date' => 'date'];
    }

    public function goal(): BelongsTo
    {
        return $this->belongsTo(SavingGoal::class, 'goal_id', 'goal_id');
    }

    public function account(): BelongsTo
    {
        return $this->belongsTo(Account::class, 'account_id', 'account_id');
    }

    public function releases(): HasMany
    {
        return $this->hasMany(self::class, 'source_contribution_id', 'contribution_id');
    }
}
