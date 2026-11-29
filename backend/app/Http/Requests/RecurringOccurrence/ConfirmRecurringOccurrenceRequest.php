<?php

namespace App\Http\Requests\RecurringOccurrence;

use Illuminate\Foundation\Http\FormRequest;

class ConfirmRecurringOccurrenceRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'account_id' => ['sometimes', 'integer', 'min:1'],
            'amount' => ['sometimes', 'numeric', 'gt:0', 'decimal:0,2', 'max:9999999999999.99'],
            'transaction_date' => ['sometimes', 'date'],
            'note' => ['sometimes', 'nullable', 'string'],
            'category_id' => ['prohibited'], 'transaction_type' => ['prohibited'], 'schedule_id' => ['prohibited'],
            'occurrence_id' => ['prohibited'], 'recurring_occurrence_id' => ['prohibited'],
            'destination_account_id' => ['prohibited'], 'location' => ['prohibited'], 'image' => ['prohibited'],
            'status' => ['prohibited'], 'user_id' => ['prohibited'],
        ];
    }
}
