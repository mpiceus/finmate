<?php

namespace App\Services\AiScan;

use App\Exceptions\AiScanFailure;
use GuzzleHttp\Exception\ConnectException;
use GuzzleHttp\Exception\RequestException;
use GuzzleHttp\Exception\TransferException;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Http;
use JsonException;
use stdClass;

final class AiServiceClient
{
    private const SCAN_PATH = '/internal/v1/transactions/scan';

    private const MAX_RESPONSE_BYTES = 65_536;

    /** @return array{url: string, token: string, connect: int, timeout: int} */
    public function configuration(): array
    {
        if (config('services.ai_scan.enabled') !== true) {
            throw new AiScanFailure(503, 'AI_SCAN_DISABLED', 'Transaction scan is disabled.');
        }

        $url = config('services.ai_scan.url');
        $token = config('services.ai_scan.token');
        $connect = config('services.ai_scan.connect_timeout');
        $timeout = config('services.ai_scan.timeout');
        $uri = is_string($url) && filter_var($url, FILTER_VALIDATE_URL) ? parse_url($url) : false;
        $secure = $uri && (
            $uri['scheme'] === 'https'
            || ($uri['scheme'] === 'http' && app()->environment('local', 'testing')
                && in_array($uri['host'], ['127.0.0.1', 'localhost', '[::1]'], true))
        );
        if (! $secure || array_intersect_key($uri, array_flip(['user', 'pass', 'query', 'fragment']))
            || ! in_array($uri['path'] ?? '', ['', '/'], true)
            || ! is_string($token) || ! preg_match('/\A[!-~]+\z/D', $token)
            || ! is_int($connect) || ! is_int($timeout) || $connect < 1 || $timeout < $connect || $timeout > 120) {
            throw new AiScanFailure(503, 'AI_NOT_CONFIGURED', 'The scan service is not configured.');
        }

        return ['url' => rtrim($url, '/').self::SCAN_PATH, 'token' => $token, 'connect' => $connect, 'timeout' => $timeout];
    }

    public function scan(array $config, UploadedFile $image, string $mime, string $context, string $requestId): stdClass
    {
        $stream = @fopen($image->getPathname(), 'rb');
        if ($stream === false) {
            throw new AiScanFailure(422, 'IMAGE_UNREADABLE', 'The image could not be read.');
        }

        try {
            $response = Http::acceptJson()
                ->withToken($config['token'])
                ->withHeader('X-Request-ID', $requestId)
                ->connectTimeout($config['connect'])
                ->timeout($config['timeout'])
                ->withOptions(['allow_redirects' => false, 'proxy' => ''])
                ->attach('image', $stream, $mime === 'image/png' ? 'scan.png' : 'scan.jpg', ['Content-Type' => $mime])
                ->post($config['url'], ['context' => $context]);
        } catch (ConnectionException|TransferException $exception) {
            $cause = $exception instanceof ConnectionException ? $exception->getPrevious() : $exception;
            $handler = $cause instanceof ConnectException
                || $cause instanceof RequestException ? $cause->getHandlerContext() : [];
            if (($handler['errno'] ?? null) === 28) {
                throw new AiScanFailure(504, 'AI_TIMEOUT', 'The scan service timed out.');
            }

            throw new AiScanFailure(503, 'AI_UNAVAILABLE', 'The scan service is temporarily unavailable.');
        } finally {
            if (is_resource($stream)) {
                fclose($stream);
            }
        }

        $status = $response->status();
        $body = $response->body();
        if (strlen($body) > self::MAX_RESPONSE_BYTES) {
            throw AiScanFailure::invalidUpstream();
        }

        if ($status !== 200) {
            $error = json_decode($body);
            $code = $error instanceof stdClass && is_string($error->code ?? null) ? $error->code : '';
            throw $this->upstreamFailure($status, $code);
        }

        try {
            $result = json_decode($body, false, 32, JSON_THROW_ON_ERROR);
        } catch (JsonException) {
            throw AiScanFailure::invalidUpstream();
        }
        if (! $result instanceof stdClass) {
            throw AiScanFailure::invalidUpstream();
        }

        return $result;
    }

    private function upstreamFailure(int $status, string $code): AiScanFailure
    {
        return match (true) {
            $status === 401 || $status === 403 => new AiScanFailure(503, 'AI_UPSTREAM_AUTH', 'The scan service is unavailable.'),
            $status === 413 => new AiScanFailure(413, 'IMAGE_TOO_LARGE', 'The image exceeds the upload limit.'),
            $status === 415 => new AiScanFailure(415, 'UNSUPPORTED_IMAGE_TYPE', 'Only single-frame JPEG and PNG images are supported.'),
            $status === 422 && $code === 'OCR_UNREADABLE' => new AiScanFailure(422, $code, 'No reliable transaction text could be read.'),
            $status === 422 && $code === 'IMAGE_UNREADABLE' => new AiScanFailure(422, $code, 'The image could not be decoded.'),
            $status === 429 || ($status === 503 && $code === 'PROVIDER_RATE_LIMITED') => new AiScanFailure(503, 'PROVIDER_RATE_LIMITED', 'The scan provider is temporarily rate limited.'),
            $status === 504 || ($status === 503 && $code === 'AI_TIMEOUT') => new AiScanFailure(504, 'AI_TIMEOUT', 'The scan service timed out.'),
            $status === 503 && $code === 'AI_BAD_RESPONSE' => AiScanFailure::invalidUpstream(),
            $status >= 500 => new AiScanFailure(503, 'AI_UNAVAILABLE', 'The scan service is temporarily unavailable.'),
            default => AiScanFailure::invalidUpstream(),
        };
    }
}
