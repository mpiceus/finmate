<?php

namespace App\Http\Controllers\Internal;

use App\Http\Controllers\Controller;
use App\Services\OccurrenceMaterializationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class RecurringMaterializationController extends Controller
{
    public function __invoke(Request $request, OccurrenceMaterializationService $service): JsonResponse
    {
        $configured = config('services.scheduler.secret');
        if (! is_string($configured) || strlen($configured) < 32) {
            return response()->json([
                'success' => false,
                'message' => 'Scheduler is not configured.',
            ], Response::HTTP_SERVICE_UNAVAILABLE);
        }

        $provided = $request->header('X-Scheduler-Secret');
        if (! is_string($provided) || ! hash_equals($configured, $provided)) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized.',
            ], Response::HTTP_UNAUTHORIZED);
        }

        $created = $service->materializeAll();

        return response()->json([
            'success' => true,
            'data' => ['created_count' => $created],
            'message' => 'Recurring occurrences materialized successfully.',
        ]);
    }
}
