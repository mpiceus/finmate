<?php

namespace App\Http\Requests\Report;

use Carbon\CarbonImmutable;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class ShowReportRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'date_from' => ['sometimes', 'date'],
            'date_to' => ['sometimes', 'date', 'after_or_equal:date_from'],
            'group_by' => ['sometimes', Rule::in(['day', 'month', 'year'])],
            'type' => ['sometimes', Rule::in(['INCOME', 'EXPENSE'])],
        ];
    }

    public function after(): array
    {
        return [function ($validator): void {
            if ($validator->errors()->hasAny(['date_from', 'date_to'])) {
                return;
            }
            if ($this->date_from && $this->date_to
                && CarbonImmutable::parse($this->date_from, config('finmate.business_timezone'))
                    ->diffInDays(CarbonImmutable::parse($this->date_to, config('finmate.business_timezone'))) > 3660) {
                $validator->errors()->add('date_to', 'Khoảng báo cáo không được vượt quá 10 năm.');
            }
        }];
    }
}
