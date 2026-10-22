<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class AccountResource extends JsonResource
{
    public static $wrap = null;

    public function toArray(Request $request): array
    {
        return [
            'account_id' => $this->account_id,
            'account_name' => $this->account_name,
            'account_type' => $this->account_type,
            'bank_name' => $this->bank_name,
            'bank_account_number' => $this->bank_account_number,
            'initial_balance' => $this->initial_balance,
            'current_balance' => $this->current_balance,
            'status' => $this->status,
            'created_at' => $this->created_at?->toISOString(),
        ];
    }
}
