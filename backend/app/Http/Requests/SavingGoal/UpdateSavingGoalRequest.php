<?php

namespace App\Http\Requests\SavingGoal;

use Illuminate\Foundation\Http\FormRequest;

class UpdateSavingGoalRequest extends FormRequest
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
            'target_amount' => ['sometimes', 'numeric', 'gt:0', 'decimal:0,2', 'max:9999999999999.99'],
            'start_date' => ['sometimes', 'date'], 'deadline' => ['sometimes', 'nullable', 'date'],
            'description' => ['sometimes', 'nullable', 'string'],
            'status' => ['prohibited'], 'goal_id' => ['prohibited'], 'user_id' => ['prohibited'], 'saved_amount' => ['prohibited'],
        ];
    }
}
