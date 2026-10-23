<?php

namespace App\Http\Requests\RecurringSchedule;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateRecurringScheduleRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    protected function prepareForValidation(): void
    {
        if ($this->has('name')) {
            $this->merge(['name' => is_string($this->name) ? trim($this->name) : $this->name]);
        }
    }

    public function rules(): array
    {
        return [
            'account_id' => ['sometimes', 'integer', 'min:1'],
            'category_id' => ['sometimes', 'integer', 'min:1'],
            'name' => ['sometimes', 'required', 'string', 'max:100'],
            'amount' => ['sometimes', 'numeric', 'gt:0', 'decimal:0,2', 'max:9999999999999.99'],
            'frequency' => ['sometimes', Rule::in(['DAILY', 'WEEKLY', 'MONTHLY', 'YEARLY'])],
            'start_date' => ['sometimes', 'date'],
            'end_date' => ['sometimes', 'nullable', 'date'],
            'transaction_type' => ['prohibited'], 'status' => ['prohibited'], 'next_occurrence' => ['prohibited'],
            'revision' => ['prohibited'], 'schedule_id' => ['prohibited'], 'user_id' => ['prohibited'],
        ];
    }
}
