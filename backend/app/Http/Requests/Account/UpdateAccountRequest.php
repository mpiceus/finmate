<?php

namespace App\Http\Requests\Account;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateAccountRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    protected function prepareForValidation(): void
    {
        foreach (['account_name', 'bank_name', 'bank_account_number'] as $field) {
            if ($this->has($field) && is_string($this->input($field))) {
                $this->merge([$field => trim($this->input($field))]);
            }
        }
    }

    public function rules(): array
    {
        return [
            'account_name' => ['sometimes', 'required', 'string', 'max:100'],
            'bank_name' => ['sometimes', 'required', 'string', 'max:100'],
            'bank_account_number' => ['sometimes', 'required', 'string', 'max:50'],
            'initial_balance' => ['sometimes', 'numeric', 'min:0', 'decimal:0,2', 'max:9999999999999.99'],
            'status' => ['sometimes', Rule::in(['ACTIVE', 'INACTIVE'])],
            'account_type' => ['prohibited'],
            'user_id' => ['prohibited'],
            'account_id' => ['prohibited'],
            'current_balance' => ['prohibited'],
        ];
    }
}
