<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class TransactionResource extends JsonResource
{
    public static $wrap = null;

    public function toArray(Request $request): array
    {
        return [
            'transaction_id' => $this->transaction_id,
            'account_id' => $this->account_id,
            'category_id' => $this->category_id,
            'transaction_type' => $this->transaction_type,
            'amount' => $this->amount,
            'transaction_date' => $this->transaction_date?->toISOString(),
            'note' => $this->note,
            'location' => $this->location,
            'image' => $this->image,
            'destination_account_id' => $this->destination_account_id,
            'status' => $this->status,
        ];
    }
}
