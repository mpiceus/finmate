<?php

use App\Exceptions\AccountConflict;
use App\Exceptions\BudgetConflict;
use App\Exceptions\GoogleAccountConflict;
use App\Exceptions\InvalidCredentials;
use App\Exceptions\InvalidGoogleToken;
use App\Exceptions\RecurringConflict;
use App\Exceptions\SavingGoalConflict;
use App\Exceptions\TransactionConflict;
use App\Http\Controllers\HealthController;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpFoundation\Response;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        apiPrefix: 'api/v1',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
        then: function (): void {
            Route::middleware('api')->get('/api/health', HealthController::class);
        },
    )
    ->withMiddleware(function (Middleware $middleware): void {
        $middleware->trustProxies(at: '*');
        $middleware->redirectGuestsTo(fn (Request $request): ?string => $request->routeIs('transactions.scan')
            ? null
            : route('login'));
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->shouldRenderJsonWhen(fn ($request): bool => $request->is('api/*') || $request->expectsJson());

        $exceptions->render(function (AuthenticationException $exception, Request $request) {
            if ($request->is('api/*')) {
                return response()->json(['success' => false, 'message' => 'Unauthenticated.'], 401);
            }
        });

        $exceptions->render(function (ValidationException $exception, Request $request) {
            if ($request->is('api/*')) {
                return response()->json([
                    'success' => false,
                    'message' => 'The given data was invalid.',
                    'errors' => $exception->errors(),
                ], 422);
            }
        });

        $exceptions->render(function (InvalidCredentials $exception, Request $request) {
            if ($request->is('api/*')) {
                return response()->json(['success' => false, 'message' => $exception->getMessage()], 401);
            }
        });

        $exceptions->render(function (InvalidGoogleToken $exception, Request $request) {
            if ($request->is('api/*')) {
                return response()->json(['success' => false, 'message' => $exception->getMessage()], 401);
            }
        });

        $exceptions->render(function (GoogleAccountConflict $exception, Request $request) {
            if ($request->is('api/*')) {
                return response()->json(['success' => false, 'message' => $exception->getMessage()], 409);
            }
        });

        $exceptions->render(function (AccountConflict $exception, Request $request) {
            if ($request->is('api/*')) {
                return response()->json(['success' => false, 'message' => $exception->getMessage()], 409);
            }
        });

        $exceptions->render(function (TransactionConflict $exception, Request $request) {
            if ($request->is('api/*')) {
                return response()->json(['success' => false, 'message' => $exception->getMessage()], 409);
            }
        });

        $exceptions->render(function (RecurringConflict $exception, Request $request) {
            if ($request->is('api/*')) {
                return response()->json(['success' => false, 'message' => $exception->getMessage()], 409);
            }
        });

        $exceptions->render(function (BudgetConflict $exception, Request $request) {
            if ($request->is('api/*')) {
                return response()->json(['success' => false, 'message' => $exception->getMessage()], 409);
            }
        });

        $exceptions->render(function (SavingGoalConflict $exception, Request $request) {
            if ($request->is('api/*')) {
                return response()->json(['success' => false, 'message' => $exception->getMessage()], 409);
            }
        });

        $exceptions->respond(function (Response $response) {
            if (! request()->is('api/*') || $response->getStatusCode() < 400) {
                return $response;
            }

            $decoded = json_decode((string) $response->getContent(), true);
            if (is_array($decoded) && array_key_exists('success', $decoded)) {
                return $response;
            }

            $status = $response->getStatusCode();
            $message = match ($status) {
                400 => 'Bad request.',
                401 => 'Unauthenticated.',
                403 => 'Forbidden.',
                404 => 'Resource not found.',
                405 => 'Method not allowed.',
                409 => 'Conflict.',
                422 => 'The given data was invalid.',
                429 => 'Too many requests.',
                default => $status >= 500 ? 'Internal server error.' : 'Request failed.',
            };

            return response()->json(['success' => false, 'message' => $message], $status);
        });
    })->create();

/*use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;

// Load environment variables before initializing database connections.
$dotenv = Dotenv\Dotenv::createImmutable(dirname(__DIR__));
$dotenv->safeLoad();

// Pass Neon endpoint ID to PostgreSQL libpq.
$pgOptions = $_ENV['PGOPTIONS'] ?? null;

if ($pgOptions !== null && $pgOptions !== '') {
    putenv("PGOPTIONS={$pgOptions}");
}

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        //
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        //
    })->create();*/
