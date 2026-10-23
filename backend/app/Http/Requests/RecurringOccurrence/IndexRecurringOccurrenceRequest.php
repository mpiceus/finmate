<?php

namespace App\Http\Requests\RecurringOccurrence;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class IndexRecurringOccurrenceRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'schedule_id' => ['sometimes', 'integer', 'min:1'],
            'account_id' => ['sometimes', 'integer', 'min:1'],
            'type' => ['sometimes', Rule::in(['INCOME', 'EXPENSE'])],
            'state' => ['sometimes', Rule::in(['UPCOMING', 'DUE', 'OVERDUE', 'PENDING', 'CONFIRMED', 'SKIPPED', 'SUPPRESSED'])],
            'date_from' => ['sometimes', 'date'],
            'date_to' => ['sometimes', 'date', 'after_or_equal:date_from'],
            'page' => ['sometimes', 'integer', 'min:1'],
            'per_page' => ['sometimes', 'integer', 'min:1', 'max:100'],
            'sort' => ['sometimes', Rule::in(['occurrence_date', 'snapshot_amount', 'occurrence_id'])],
            'direction' => ['sometimes', Rule::in(['asc', 'desc'])],
        ];
    }
}
