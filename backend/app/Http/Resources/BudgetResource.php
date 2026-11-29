<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class BudgetResource extends JsonResource
{
    public static $wrap = null;

    public function toArray(Request $request): array
    {
        return [
            'budget_id' => $this->budget_id,
            'name' => $this->name,
            'limit_amount' => $this->limit_amount,
            'start_date' => $this->start_date?->toDateString(),
            'end_date' => $this->end_date?->toDateString(),
            'alert_threshold' => $this->alert_threshold,
            'status' => $this->status,
            'summary' => $this->getAttribute('summary'),
        ];
    }
}
