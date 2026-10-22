<?php

namespace App\Http\Requests\Category;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class IndexCategoryRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    protected function prepareForValidation(): void
    {
        foreach (['tree'] as $field) {
            if ($this->has($field)) {
                $this->merge([$field => filter_var($this->input($field), FILTER_VALIDATE_BOOLEAN, FILTER_NULL_ON_FAILURE)]);
            }
        }
    }

    public function rules(): array
    {
        return [
            'type' => ['sometimes', Rule::in(['INCOME', 'EXPENSE'])],
            'status' => ['sometimes', Rule::in(['ACTIVE', 'INACTIVE'])],
            'parent_id' => ['sometimes', 'nullable', 'integer', 'min:1'],
            'tree' => ['sometimes', 'boolean'],
            'page' => ['sometimes', 'integer', 'min:1'],
            'per_page' => ['sometimes', 'integer', 'min:1', 'max:100'],
            'sort' => ['sometimes', Rule::in(['category_name', 'category_type', 'status', 'category_id'])],
            'direction' => ['sometimes', Rule::in(['asc', 'desc'])],
        ];
    }
}
