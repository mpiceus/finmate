<?php

namespace App\Http\Requests\SavingGoal;

use Illuminate\Foundation\Http\FormRequest;

class CompleteSavingGoalRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'expenses' => ['required', 'array', 'min:1'],
            'expenses.*.account_id' => ['required', 'integer', 'min:1'],
            'expenses.*.category_id' => ['required', 'integer', 'min:1'],
            'expenses.*.amount' => ['required', 'numeric', 'gt:0', 'decimal:0,2', 'max:9999999999999.99'],
            'expenses.*.transaction_date' => ['sometimes', 'date'],
            'expenses.*.note' => ['sometimes', 'nullable', 'string'],
            'status' => ['prohibited'], 'goal_id' => ['prohibited'],
        ];
    }
}
