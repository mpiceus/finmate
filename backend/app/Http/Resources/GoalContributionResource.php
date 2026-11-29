<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class GoalContributionResource extends JsonResource
{
    public static $wrap = null;

    public function toArray(Request $request): array
    {
        return ['contribution_id' => $this->contribution_id, 'goal_id' => $this->goal_id, 'account_id' => $this->account_id,
            'amount' => $this->amount, 'contribution_date' => $this->contribution_date?->toDateString(), 'note' => $this->note,
            'entry_type' => $this->entry_type, 'source_contribution_id' => $this->source_contribution_id];
    }
}
