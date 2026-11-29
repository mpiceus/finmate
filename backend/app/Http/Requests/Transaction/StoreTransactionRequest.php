<?php

namespace App\Http\Requests\Transaction;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreTransactionRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'account_id' => ['required', 'integer', 'min:1'],
            'category_id' => ['required_unless:transaction_type,TRANSFER', 'nullable', 'integer', 'min:1'],
            'transaction_type' => ['required', Rule::in(['INCOME', 'EXPENSE', 'TRANSFER'])],
            'amount' => ['required', 'numeric', 'gt:0', 'decimal:0,2', 'max:9999999999999.99'],
            'transaction_date' => ['required', 'date'],
            'note' => ['sometimes', 'nullable', 'string'],
            'location' => ['sometimes', 'nullable', 'string', 'max:255'],
            'image' => ['sometimes', 'nullable', 'string', 'max:2048'],
            'destination_account_id' => ['required_if:transaction_type,TRANSFER', 'nullable', 'integer', 'min:1', 'different:account_id'],
            'status' => ['prohibited'], 'schedule_id' => ['prohibited'], 'saving_goal_id' => ['prohibited'], 'user_id' => ['prohibited'],
            'transaction_id' => ['prohibited'], 'current_balance' => ['prohibited'],
        ];
    }
}
