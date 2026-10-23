<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class RecurringScheduleResource extends JsonResource
{
    public static $wrap = null;

    public function toArray(Request $request): array
    {
        return [
            'schedule_id' => $this->schedule_id,
            'account_id' => $this->account_id,
            'category_id' => $this->category_id,
            'name' => $this->name,
            'transaction_type' => $this->transaction_type,
            'amount' => $this->amount,
            'frequency' => $this->frequency,
            'start_date' => $this->start_date?->toDateString(),
            'end_date' => $this->end_date?->toDateString(),
            'next_occurrence' => $this->next_occurrence?->toDateString(),
            'status' => $this->status,
            'revision' => $this->revision,
        ];
    }
}
