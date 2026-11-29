<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\RecurringForecast\ShowRecurringForecastRequest;
use App\Models\Account;
use App\Services\RecurringForecastService;
use Illuminate\Http\JsonResponse;

class RecurringForecastController extends Controller
{
    public function show(ShowRecurringForecastRequest $request, RecurringForecastService $service): JsonResponse
    {
        $accountId = $request->validated('account_id');
        if ($accountId !== null) {
            Account::query()->where('user_id', $request->user()->user_id)->whereKey($accountId)->firstOrFail();
        }

        return response()->json(['success' => true, 'data' => $service->forecast($request->user()->user_id, $accountId), 'message' => 'Lấy dự báo định kỳ thành công']);
    }
}
