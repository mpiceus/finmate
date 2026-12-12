<?php

use App\Http\Controllers\Api\V1\AccountController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\BudgetController;
use App\Http\Controllers\Api\V1\CategoryController;
use App\Http\Controllers\Api\V1\RecurringForecastController;
use App\Http\Controllers\Api\V1\RecurringOccurrenceController;
use App\Http\Controllers\Api\V1\RecurringScheduleController;
use App\Http\Controllers\Api\V1\ReportController;
use App\Http\Controllers\Api\V1\SavingGoalController;
use App\Http\Controllers\Api\V1\TransactionController;
use App\Http\Controllers\Api\V1\TransactionScanController;
use App\Http\Controllers\Api\V1\UserController;
use App\Http\Controllers\Internal\RecurringMaterializationController;
use Illuminate\Support\Facades\Route;

Route::post('internal/scheduler/recurring-materialization', RecurringMaterializationController::class)
    ->middleware('throttle:6,1');

Route::prefix('auth')->middleware('throttle:auth')->group(function (): void {
    Route::post('register', [AuthController::class, 'register']);
    Route::post('login', [AuthController::class, 'login']);
    Route::post('google', [AuthController::class, 'google']);
});

Route::middleware('auth:sanctum')->prefix('auth')->group(function (): void {
    Route::post('logout', [AuthController::class, 'logout']);
    Route::get('me', [UserController::class, 'show']);
});

Route::middleware('auth:sanctum')->prefix('users')->group(function (): void {
    Route::get('me', [UserController::class, 'show']);
    Route::patch('me', [UserController::class, 'update']);
    Route::patch('me/password', [UserController::class, 'updatePassword']);
});

Route::middleware('auth:sanctum')->prefix('accounts')->group(function (): void {
    Route::get('/', [AccountController::class, 'index']);
    Route::post('/', [AccountController::class, 'store']);
    Route::get('summary', [AccountController::class, 'summary']);
    Route::get('{account}', [AccountController::class, 'show'])->whereNumber('account');
    Route::patch('{account}', [AccountController::class, 'update'])->whereNumber('account');
});

Route::middleware('auth:sanctum')->prefix('categories')->group(function (): void {
    Route::get('/', [CategoryController::class, 'index']);
    Route::post('/', [CategoryController::class, 'store']);
    Route::get('{category}', [CategoryController::class, 'show'])->whereNumber('category');
    Route::patch('{category}', [CategoryController::class, 'update'])->whereNumber('category');
    Route::delete('{category}', [CategoryController::class, 'destroy'])->whereNumber('category');
});

Route::middleware('auth:sanctum')->prefix('transactions')->group(function (): void {
    Route::get('/', [TransactionController::class, 'index']);
    Route::post('/', [TransactionController::class, 'store']);
    Route::post('scan', TransactionScanController::class)->name('transactions.scan');
    Route::get('{transaction}', [TransactionController::class, 'show'])->whereNumber('transaction');
    Route::patch('{transaction}', [TransactionController::class, 'update'])->whereNumber('transaction');
    Route::delete('{transaction}', [TransactionController::class, 'destroy'])->whereNumber('transaction');
});

Route::middleware('auth:sanctum')->prefix('recurring-schedules')->group(function (): void {
    Route::get('/', [RecurringScheduleController::class, 'index']);
    Route::post('/', [RecurringScheduleController::class, 'store']);
    Route::get('{schedule}', [RecurringScheduleController::class, 'show'])->whereNumber('schedule');
    Route::patch('{schedule}', [RecurringScheduleController::class, 'update'])->whereNumber('schedule');
    Route::post('{schedule}/pause', [RecurringScheduleController::class, 'pause'])->whereNumber('schedule');
    Route::post('{schedule}/resume', [RecurringScheduleController::class, 'resume'])->whereNumber('schedule');
});

Route::middleware('auth:sanctum')->prefix('recurring-occurrences')->group(function (): void {
    Route::get('/', [RecurringOccurrenceController::class, 'index']);
    Route::post('materialization', [RecurringOccurrenceController::class, 'materialize']);
    Route::get('{occurrence}', [RecurringOccurrenceController::class, 'show'])->whereNumber('occurrence');
    Route::post('{occurrence}/confirmation', [RecurringOccurrenceController::class, 'confirm'])->whereNumber('occurrence');
    Route::post('{occurrence}/skip', [RecurringOccurrenceController::class, 'skip'])->whereNumber('occurrence');
    Route::post('{occurrence}/reopen', [RecurringOccurrenceController::class, 'reopen'])->whereNumber('occurrence');
});

Route::middleware('auth:sanctum')->get('recurring-forecasts', [RecurringForecastController::class, 'show']);

Route::middleware('auth:sanctum')->prefix('budgets')->group(function (): void {
    Route::get('/', [BudgetController::class, 'index']);
    Route::post('/', [BudgetController::class, 'store']);
    Route::get('{budget}/summary', [BudgetController::class, 'summary'])->whereNumber('budget');
    Route::get('{budget}', [BudgetController::class, 'show'])->whereNumber('budget');
    Route::patch('{budget}', [BudgetController::class, 'update'])->whereNumber('budget');
    Route::delete('{budget}', [BudgetController::class, 'destroy'])->whereNumber('budget');
});

Route::middleware('auth:sanctum')->prefix('saving-goals')->group(function (): void {
    Route::get('/', [SavingGoalController::class, 'index']);
    Route::post('/', [SavingGoalController::class, 'store']);
    Route::get('reservations', [SavingGoalController::class, 'reservations']);
    Route::get('{goal}/summary', [SavingGoalController::class, 'summary'])->whereNumber('goal');
    Route::get('{goal}/forecast', [SavingGoalController::class, 'forecast'])->whereNumber('goal');
    Route::get('{goal}/contributions', [SavingGoalController::class, 'contributions'])->whereNumber('goal');
    Route::post('{goal}/contributions', [SavingGoalController::class, 'contribute'])->whereNumber('goal');
    Route::post('{goal}/contributions/{contribution}/releases', [SavingGoalController::class, 'release'])->whereNumber(['goal', 'contribution']);
    Route::post('{goal}/completion', [SavingGoalController::class, 'complete'])->whereNumber('goal');
    Route::get('{goal}', [SavingGoalController::class, 'show'])->whereNumber('goal');
    Route::patch('{goal}', [SavingGoalController::class, 'update'])->whereNumber('goal');
    Route::delete('{goal}', [SavingGoalController::class, 'destroy'])->whereNumber('goal');
});

Route::middleware('auth:sanctum')->prefix('reports')->group(function (): void {
    Route::get('overview', [ReportController::class, 'overview']);
    Route::get('cash-flow', [ReportController::class, 'cashFlow']);
    Route::get('categories', [ReportController::class, 'categories']);
    Route::get('accounts', [ReportController::class, 'accounts']);
    Route::get('budgets', [ReportController::class, 'budgets']);
    Route::get('saving-goals', [ReportController::class, 'savingGoals']);
    Route::get('recurring', [ReportController::class, 'recurring']);
});
