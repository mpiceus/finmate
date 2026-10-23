<?php

namespace App\Http\Requests\Transaction;

use Illuminate\Foundation\Http\FormRequest;

class UpdateTransactionRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'account_id' => ['sometimes', 'integer', 'min:1'],
            'category_id' => ['sometimes', 'nullable', 'integer', 'min:1'],
            'amount' => ['sometimes', 'numeric', 'gt:0', 'decimal:0,2', 'max:9999999999999.99'],
            'transaction_date' => ['sometimes', 'date'],
            'note' => ['sometimes', 'nullable', 'string'],
            'location' => ['sometimes', 'nullable', 'string', 'max:255'],
            'image' => ['sometimes', 'nullable', 'string', 'max:2048'],
            'destination_account_id' => ['sometimes', 'nullable', 'integer', 'min:1'],
            'transaction_type' => ['prohibited'], 'status' => ['prohibited'], 'schedule_id' => ['prohibited'], 'saving_goal_id' => ['prohibited'],
            'user_id' => ['prohibited'], 'transaction_id' => ['prohibited'], 'current_balance' => ['prohibited'],
        ];
    }
}
