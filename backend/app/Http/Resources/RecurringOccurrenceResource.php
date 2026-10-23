<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class RecurringOccurrenceResource extends JsonResource
{
    public static $wrap = null;

    public function toArray(Request $request): array
    {
        $completed = $this->relationLoaded('transactions')
            ? $this->transactions->firstWhere('status', 'COMPLETED')
            : null;

        return [
            'occurrence_id' => $this->occurrence_id,
            'schedule_id' => $this->schedule_id,
            'occurrence_date' => $this->occurrence_date?->toDateString(),
            'status' => $this->status,
            'display_state' => $this->displayState(),
            'name' => $this->snapshot_name,
            'transaction_type' => $this->snapshot_type,
            'amount' => $this->snapshot_amount,
            'account_id' => $this->snapshot_account_id,
            'category_id' => $this->snapshot_category_id,
            'schedule_revision' => $this->schedule_revision,
            'transaction' => $completed ? TransactionResource::make($completed)->resolve() : null,
            'created_at' => $this->created_at?->toISOString(),
            'updated_at' => $this->updated_at?->toISOString(),
        ];
    }
}
