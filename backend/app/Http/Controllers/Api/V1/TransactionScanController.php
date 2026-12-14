<?php

namespace App\Http\Controllers\Api\V1;

use App\Exceptions\AiScanFailure;
use App\Http\Controllers\Controller;
use App\Models\User;
use App\Services\AiScan\AiScanCategoryContext;
use App\Services\AiScan\AiScanDraft;
use App\Services\AiScan\AiServiceClient;
use App\Services\AiScan\ScanImage;
use Illuminate\Cache\RateLimiter;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;
use Throwable;

final class TransactionScanController extends Controller
{
    public function __invoke(Request $request, AiServiceClient $client, AiScanCategoryContext $categories): JsonResponse
    {
        $requestId = (string) Str::uuid();
        $started = hrtime(true);
        $status = 200;
        $code = null;

        try {
            $config = $client->configuration();
            /** @var User $user */
            $user = $request->user();
            $this->applyRateLimit($user);
            [$image, $mime] = ScanImage::fromRequest($request);
            $context = $categories->build($user);
            Log::info('transaction.scan.context', [
                'request_id' => $requestId, 'category_count' => count($context['keys']),
                'limited' => $context['limited'],
            ]);
            $result = $client->scan($config, $image, $mime, $context['json'], $requestId);
            $draft = AiScanDraft::validate($result, $requestId);
            $data = $this->mapDraft($draft, $context, $user, $categories);

            return response()->json([
                'success' => true, 'data' => $data, 'message' => 'Transaction draft extracted.',
            ], 200, ['X-Request-ID' => $requestId]);
        } catch (AiScanFailure $failure) {
            $status = $failure->status;
            $code = $failure->errorCode;
            $body = [
                'success' => false, 'message' => $failure->getMessage(), 'code' => $code, 'request_id' => $requestId,
            ];
            if ($failure->errors !== []) {
                $body['errors'] = $failure->errors;
            }

            return response()->json($body, $status, ['X-Request-ID' => $requestId, ...$failure->headers]);
        } catch (Throwable) {
            // Prevent exception traces (including DB bindings or HTTP headers) from
            // entering the global error logger for this endpoint.
            $status = 503;
            $code = 'AI_SCAN_UNAVAILABLE';

            return response()->json([
                'success' => false, 'message' => 'Transaction scan is temporarily unavailable.',
                'code' => $code, 'request_id' => $requestId,
            ], $status, ['X-Request-ID' => $requestId]);
        } finally {
            Log::log($status >= 500 ? 'warning' : 'info', 'transaction.scan', [
                'request_id' => $requestId, 'status' => $status,
                'duration_ms' => round((hrtime(true) - $started) / 1_000_000, 1), 'code' => $code,
            ]);
        }
    }

    private function applyRateLimit(User $user): void
    {
        $store = config('services.ai_scan.rate_store');
        $limit = config('services.ai_scan.rate_per_minute');
        $drivers = ['file', 'redis', 'memcached'];
        if (app()->environment('testing')) {
            $drivers[] = 'array';
        }
        if (! is_string($store) || ! in_array(config("cache.stores.{$store}.driver"), $drivers, true)
            || ! is_int($limit) || $limit < 1) {
            throw new AiScanFailure(503, 'AI_NOT_CONFIGURED', 'The scan service is not configured.');
        }

        $cache = Cache::store($store);
        $limiter = new RateLimiter($cache);
        $key = 'transaction-scan:user:'.$user->getKey();
        // Serialize per-user checks to protect quota under concurrent uploads.
        $lock = $cache->lock($key.':lock', 5);
        if (! $lock->get()) {
            throw new AiScanFailure(429, 'AI_SCAN_RATE_LIMITED', 'Too many scan requests.', headers: ['Retry-After' => '1']);
        }
        try {
            if ($limiter->tooManyAttempts($key, $limit)) {
                throw new AiScanFailure(429, 'AI_SCAN_RATE_LIMITED', 'Too many scan requests.',
                    headers: ['Retry-After' => (string) max(1, $limiter->availableIn($key))]);
            }
            $limiter->hit($key, 60);
        } finally {
            $lock->release();
        }
    }

    private function mapDraft(array $draft, array $context, User $user, AiScanCategoryContext $categories): array
    {
        $key = $draft['category_key'];
        $type = $draft['transaction_type'];
        $entry = $key === null ? null : ($context['keys'][$key] ?? null);
        $category = $entry === null ? null : $categories->resolve($user, $entry, $type);
        Log::info('transaction.scan.mapping', [
            'request_id' => $draft['request_id'], 'key_present' => $key !== null,
            'key_known' => $entry !== null, 'mapped' => $category !== null,
            'reason' => $category !== null ? 'accepted' : ($entry === null ? 'missing_or_unknown_key' : 'ownership_status_or_type_rejected'),
        ]);
        $warnings = $draft['warnings'];
        if ($context['limited']) {
            $warnings[] = 'CATEGORY_CONTEXT_LIMITED';
        }
        if ($category === null && ($key !== null || in_array($type, ['INCOME', 'EXPENSE'], true))) {
            $warnings[] = 'CATEGORY_UNRESOLVED';
        }

        $missing = [];
        foreach (['amount', 'currency', 'transaction_date', 'note'] as $field) {
            if ($draft['extracted'][$field] === null) {
                $missing[] = $field;
            }
        }
        if ($type === 'UNKNOWN') {
            $missing[] = 'transaction_type';
        }
        if ($category === null) {
            $missing[] = 'category_id';
        }

        return [
            'request_id' => $draft['request_id'],
            'extracted' => $draft['extracted'],
            'classification' => [
                'transaction_type' => $type,
                'category_id' => $category === null ? null : (int) $category->getKey(),
                'category_name' => $category?->category_name,
            ],
            'missing_fields' => $missing,
            'warnings' => array_values(array_unique($warnings)),
            'requires_confirmation' => true,
        ];
    }
}
