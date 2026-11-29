<?php

namespace App\Http\Requests\Category;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateCategoryRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    protected function prepareForValidation(): void
    {
        foreach (['category_name', 'icon'] as $field) {
            if ($this->has($field) && is_string($this->input($field))) {
                $this->merge([$field => trim($this->input($field))]);
            }
        }
    }

    public function rules(): array
    {
        return [
            'category_name' => ['sometimes', 'required', 'string', 'max:100'],
            'icon' => ['sometimes', 'nullable', 'string', 'max:100'],
            'need_type' => ['sometimes', 'nullable', Rule::in(['REQUIRED', 'ESSENTIAL', 'WANT'])],
            'parent_category_id' => ['sometimes', 'nullable', 'integer', 'min:1'],
            'status' => ['sometimes', Rule::in(['ACTIVE', 'INACTIVE'])],
            'category_type' => ['prohibited'],
            'user_id' => ['prohibited'],
            'category_id' => ['prohibited'],
        ];
    }
}
