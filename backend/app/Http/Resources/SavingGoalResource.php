<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class SavingGoalResource extends JsonResource
{
    public static $wrap = null;

    public function toArray(Request $request): array
    {
        return ['goal_id' => $this->goal_id, 'name' => $this->name, 'target_amount' => $this->target_amount,
            'start_date' => $this->start_date?->toDateString(), 'deadline' => $this->deadline?->toDateString(),
            'description' => $this->description, 'status' => $this->status, 'summary' => $this->getAttribute('summary')];
    }
}
