<?php

namespace App\Http\Requests\RecurringSchedule;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreRecurringScheduleRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    protected function prepareForValidation(): void
    {
        $this->merge(['name' => is_string($this->name) ? trim($this->name) : $this->name]);
    }

    public function rules(): array
    {
        return [
            'account_id' => ['required', 'integer', 'min:1'],
            'category_id' => ['required', 'integer', 'min:1'],
            'name' => ['required', 'string', 'max:100'],
            'transaction_type' => ['required', Rule::in(['INCOME', 'EXPENSE'])],
            'amount' => ['required', 'numeric', 'gt:0', 'decimal:0,2', 'max:9999999999999.99'],
            'frequency' => ['required', Rule::in(['DAILY', 'WEEKLY', 'MONTHLY', 'YEARLY'])],
            'start_date' => ['required', 'date'],
            'end_date' => ['sometimes', 'nullable', 'date', 'after_or_equal:start_date'],
            'status' => ['prohibited'], 'next_occurrence' => ['prohibited'], 'revision' => ['prohibited'],
            'schedule_id' => ['prohibited'], 'user_id' => ['prohibited'],
        ];
    }
}
