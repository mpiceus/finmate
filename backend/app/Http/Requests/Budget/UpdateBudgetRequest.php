<?php

namespace App\Http\Requests\Budget;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateBudgetRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    protected function prepareForValidation(): void
    {
        if ($this->has('name') && is_string($this->input('name'))) {
            $this->merge(['name' => trim($this->input('name'))]);
        }
    }

    public function rules(): array
    {
        return [
            'name' => ['sometimes', 'required', 'string', 'max:100'],
            'limit_amount' => ['sometimes', 'numeric', 'gt:0', 'decimal:0,2', 'max:9999999999999.99'],
            'start_date' => ['sometimes', 'date'],
            'end_date' => ['sometimes', 'date'],
            'alert_threshold' => ['sometimes', 'numeric', 'between:0,100', 'decimal:0,2'],
            'status' => ['sometimes', Rule::in(['ACTIVE', 'INACTIVE'])],
            'budget_id' => ['prohibited'],
            'user_id' => ['prohibited'],
            'spent_amount' => ['prohibited'],
        ];
    }
}
