<?php

namespace App\Http\Requests\RecurringForecast;

use Illuminate\Foundation\Http\FormRequest;

class ShowRecurringForecastRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return ['account_id' => ['sometimes', 'integer', 'min:1']];
    }
}
