<?php

namespace App\Http\Requests\SavingGoal;

use Illuminate\Foundation\Http\FormRequest;

class StoreContributionRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'account_id' => ['required', 'integer', 'min:1'],
            'amount' => ['required', 'numeric', 'gt:0', 'decimal:0,2', 'max:9999999999999.99'],
            'contribution_date' => ['sometimes', 'date'], 'note' => ['sometimes', 'nullable', 'string'],
            'goal_id' => ['prohibited'], 'entry_type' => ['prohibited'], 'source_contribution_id' => ['prohibited'],
        ];
    }
}
