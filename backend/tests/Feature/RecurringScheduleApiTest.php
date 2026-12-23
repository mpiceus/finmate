<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\Category;
use App\Models\RecurringOccurrence;
use App\Models\RecurringSchedule;
use App\Models\Transaction;
use App\Models\User;
use App\Services\AccountBalanceService;
use App\Services\RecurrenceCalculator;
use Carbon\CarbonImmutable;
use Illuminate\Database\Events\QueryExecuted;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class RecurringScheduleApiTest extends TestCase
{
    use DatabaseTransactions;

    protected function tearDown(): void
    {
        CarbonImmutable::setTestNow();
        parent::tearDown();
    }

    public function test_create_list_show_update_and_ownership(): void
    {
        $this->travelToLocal('2026-11-01');
        [$user, $token] = $this->userWithToken();
        [, $otherToken] = $this->userWithToken();
        $account = $this->account($user, '10000000.00');
        $category = $this->category($user, 'EXPENSE');

        $created = $this->withToken($token)->postJson('/api/v1/recurring-schedules', $this->schedulePayload($account, $category))
            ->assertCreated()->assertJsonPath('data.schedule.status', 'ACTIVE');
        $id = $created->json('data.schedule.schedule_id');
        $this->assertDatabaseHas('recurring_occurrences', ['schedule_id' => $id, 'occurrence_date' => '2026-11-15', 'status' => 'PENDING']);

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/recurring-schedules?type=EXPENSE')->assertOk()->assertJsonPath('data.schedules.0.schedule_id', $id);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/recurring-schedules/{$id}", ['name' => ' Tiền nhà mới ', 'amount' => '5500000.00'])
            ->assertOk()->assertJsonPath('data.schedule.name', 'Tiền nhà mới')->assertJsonPath('data.schedule.revision', 2);
        $this->app['auth']->forgetGuards();
        $this->withToken($otherToken)->getJson("/api/v1/recurring-schedules/{$id}")->assertNotFound();
    }

    public function test_schedule_validation_rejects_invalid_types_references_and_protected_fields(): void
    {
        [$user, $token] = $this->userWithToken();
        [$other] = $this->userWithToken();
        $account = $this->account($user, '100.00');
        $foreign = $this->account($other, '100.00');
        $expense = $this->category($user, 'EXPENSE');

        $this->withToken($token)->postJson('/api/v1/recurring-schedules', [
            ...$this->schedulePayload($account, $expense),
            'account_id' => $foreign->account_id,
            'transaction_type' => 'TRANSFER',
            'frequency' => 'HOURLY',
            'amount' => '0',
            'status' => 'ACTIVE',
        ])->assertUnprocessable()->assertJsonValidationErrors(['transaction_type', 'frequency', 'amount', 'status']);

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson('/api/v1/recurring-schedules', [
            ...$this->schedulePayload($account, $expense), 'account_id' => $foreign->account_id,
        ])->assertUnprocessable()->assertJsonValidationErrors(['account_id']);
    }

    public function test_monthly_and_yearly_recurrence_clamp_without_drift(): void
    {
        $calculator = app(RecurrenceCalculator::class);
        $tz = config('finmate.business_timezone');
        $dates = $calculator->datesBetween(
            CarbonImmutable::parse('2026-01-31', $tz), 'MONTHLY',
            CarbonImmutable::parse('2026-01-01', $tz), CarbonImmutable::parse('2026-04-30', $tz),
        );
        $this->assertSame(['2026-01-31', '2026-02-28', '2026-03-31', '2026-04-30'], array_map(fn ($date) => $date->toDateString(), $dates));

        $yearly = $calculator->datesBetween(
            CarbonImmutable::parse('2028-02-29', $tz), 'YEARLY',
            CarbonImmutable::parse('2028-01-01', $tz), CarbonImmutable::parse('2032-12-31', $tz),
        );
        $this->assertSame(['2028-02-29', '2029-02-28', '2030-02-28', '2031-02-28', '2032-02-29'], array_map(fn ($date) => $date->toDateString(), $yearly));
    }

    public function test_pause_suppresses_future_pending_and_resume_does_not_backfill_pause_gap(): void
    {
        $this->travelToLocal('2026-11-01');
        config(['finmate.recurring_forecast_days' => 30]);
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1000.00');
        $category = $this->category($user, 'EXPENSE');
        $payload = $this->schedulePayload($account, $category, ['frequency' => 'DAILY', 'start_date' => '2026-11-01']);
        $id = $this->withToken($token)->postJson('/api/v1/recurring-schedules', $payload)->json('data.schedule.schedule_id');

        $this->travelToLocal('2026-11-05');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/recurring-schedules/{$id}/pause")->assertOk()->assertJsonPath('data.schedule.status', 'PAUSED');
        $this->assertDatabaseHas('recurring_occurrences', ['schedule_id' => $id, 'occurrence_date' => '2026-11-06', 'status' => 'SUPPRESSED', 'suppression_reason' => 'PAUSE']);
        $this->assertDatabaseHas('recurring_occurrences', ['schedule_id' => $id, 'occurrence_date' => '2026-11-05', 'status' => 'PENDING']);

        $this->travelToLocal('2026-11-20');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/recurring-schedules/{$id}/resume")->assertOk()->assertJsonPath('data.schedule.status', 'ACTIVE');
        $this->assertDatabaseHas('recurring_occurrences', ['schedule_id' => $id, 'occurrence_date' => '2026-11-19', 'status' => 'SUPPRESSED']);
        $this->assertDatabaseHas('recurring_occurrences', ['schedule_id' => $id, 'occurrence_date' => '2026-11-20', 'status' => 'PENDING']);
    }

    public function test_materialization_catches_overdue_backlog_outside_forecast_window(): void
    {
        $this->travelToLocal('2026-11-01');
        config(['finmate.recurring_forecast_days' => 1]);
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1000.00');
        $category = $this->category($user, 'EXPENSE');
        $id = $this->withToken($token)->postJson('/api/v1/recurring-schedules', $this->schedulePayload($account, $category, [
            'frequency' => 'DAILY', 'start_date' => '2026-11-01',
        ]))->json('data.schedule.schedule_id');

        $this->travelToLocal('2026-11-10');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson('/api/v1/recurring-occurrences/materialization')->assertOk();
        $this->assertDatabaseHas('recurring_occurrences', ['schedule_id' => $id, 'occurrence_date' => '2026-11-03', 'status' => 'PENDING']);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/recurring-occurrences?state=OVERDUE&per_page=100')
            ->assertOk()->assertJsonFragment(['occurrence_date' => '2026-11-03', 'display_state' => 'OVERDUE']);
    }

    public function test_edit_preserves_due_history_and_reconciles_only_future_pending(): void
    {
        $this->travelToLocal('2026-11-01');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1000.00');
        $category = $this->category($user, 'EXPENSE');
        $id = $this->withToken($token)->postJson('/api/v1/recurring-schedules', $this->schedulePayload($account, $category, [
            'frequency' => 'WEEKLY', 'start_date' => '2026-11-01', 'amount' => '100.00',
        ]))->json('data.schedule.schedule_id');

        $this->travelToLocal('2026-11-08');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/recurring-schedules/{$id}", ['amount' => '200.00', 'frequency' => 'MONTHLY'])->assertOk();
        $this->assertDatabaseHas('recurring_occurrences', ['schedule_id' => $id, 'occurrence_date' => '2026-11-08', 'snapshot_amount' => '100.00']);
        $this->assertDatabaseHas('recurring_occurrences', ['schedule_id' => $id, 'occurrence_date' => '2026-11-15', 'status' => 'SUPPRESSED', 'suppression_reason' => 'SCHEDULE_EDIT']);
        $this->assertDatabaseHas('recurring_occurrences', ['schedule_id' => $id, 'occurrence_date' => '2026-12-01', 'snapshot_amount' => '200.00', 'status' => 'PENDING']);
    }

    public function test_confirmation_is_atomic_idempotent_and_rejects_different_retry(): void
    {
        $this->travelToLocal('2026-11-01');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1000.00');
        $category = $this->category($user, 'EXPENSE');
        $occurrence = $this->createOccurrence($token, $account, $category, ['amount' => '100.00']);

        $queries = [];
        DB::listen(function (QueryExecuted $query) use (&$queries): void {
            $queries[] = strtolower($query->sql);
        });
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$occurrence}/confirmation", [
            'recurring_occurrence_id' => $occurrence,
            'category_id' => $category->category_id,
            'image' => 'receipt.jpg',
        ])->assertUnprocessable()
            ->assertJsonValidationErrors(['recurring_occurrence_id', 'category_id', 'image']);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$occurrence}/confirmation")
            ->assertCreated()->assertJsonPath('data.transaction.amount', '100.00');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$occurrence}/confirmation")
            ->assertOk();
        $this->assertSame(1, Transaction::query()->where('recurring_occurrence_id', $occurrence)->where('status', 'COMPLETED')->count());
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$occurrence}/confirmation", ['amount' => '120.00'])->assertConflict();
        $this->assertTrue(collect($queries)->contains(fn ($sql) => str_contains($sql, 'pg_advisory_xact_lock')));
        $this->assertTrue(collect($queries)->contains(fn ($sql) => str_contains($sql, 'for update')));
    }

    public function test_confirmation_overrides_and_insufficient_balance_roll_back(): void
    {
        $this->travelToLocal('2026-11-01');
        [$user, $token] = $this->userWithToken();
        $a = $this->account($user, '50.00');
        $b = $this->account($user, '200.00', 'SAVINGS');
        $category = $this->category($user, 'EXPENSE');
        $occurrence = $this->createOccurrence($token, $a, $category, ['amount' => '100.00']);

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$occurrence}/confirmation")
            ->assertConflict();
        $this->assertDatabaseHas('recurring_occurrences', ['occurrence_id' => $occurrence, 'status' => 'PENDING']);
        $this->assertDatabaseMissing('transactions', ['recurring_occurrence_id' => $occurrence]);

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$occurrence}/confirmation", [
            'account_id' => $b->account_id, 'amount' => '150.00', 'transaction_date' => '2026-11-15 09:00:00', 'note' => 'Đã trả',
        ])->assertCreated()->assertJsonPath('data.transaction.account_id', $b->account_id)->assertJsonPath('data.transaction.note', 'Đã trả');
    }

    public function test_skip_reopen_and_cross_user_protection(): void
    {
        $this->travelToLocal('2026-11-01');
        [$user, $token] = $this->userWithToken();
        [, $otherToken] = $this->userWithToken();
        $occurrence = $this->createOccurrence($token, $this->account($user, '100.00'), $this->category($user, 'EXPENSE'));

        $this->app['auth']->forgetGuards();
        $this->withToken($otherToken)->postJson("/api/v1/recurring-occurrences/{$occurrence}/skip")->assertNotFound();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$occurrence}/skip")->assertOk()->assertJsonPath('data.occurrence.status', 'SKIPPED');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$occurrence}/reopen")->assertOk()->assertJsonPath('data.occurrence.status', 'PENDING');
    }

    public function test_cancel_preserves_history_and_allows_reconfirmation(): void
    {
        $this->travelToLocal('2026-11-01');
        [$user, $token] = $this->userWithToken();
        $occurrence = $this->createOccurrence($token, $this->account($user, '500.00'), $this->category($user, 'EXPENSE'), ['amount' => '100.00']);
        $this->app['auth']->forgetGuards();
        $first = $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$occurrence}/confirmation")->json('data.transaction.transaction_id');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->deleteJson("/api/v1/transactions/{$first}")->assertNoContent();
        $this->assertDatabaseHas('transactions', ['transaction_id' => $first, 'status' => 'CANCELLED', 'recurring_occurrence_id' => $occurrence]);
        $this->assertDatabaseHas('recurring_occurrences', ['occurrence_id' => $occurrence, 'status' => 'PENDING']);

        $this->app['auth']->forgetGuards();
        $second = $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$occurrence}/confirmation")->assertCreated()->json('data.transaction.transaction_id');
        $this->assertNotSame($first, $second);
        $this->assertSame(1, Transaction::query()->where('recurring_occurrence_id', $occurrence)->where('status', 'COMPLETED')->count());
        $this->assertSame(2, Transaction::query()->where('recurring_occurrence_id', $occurrence)->count());
    }

    public function test_TC_IT_REC_255_cancelling_confirmed_income_rolls_back_occurrence_when_later_expense_needs_it(): void
    {
        $this->travelToLocal('2026-11-15');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '0.00');
        $income = $this->category($user, 'INCOME');
        $expense = $this->category($user, 'EXPENSE');
        $occurrence = $this->createOccurrence($token, $account, $income, ['amount' => '100000.00', 'start_date' => '2026-11-15']);
        $this->app['auth']->forgetGuards();
        $incomeTransaction = $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$occurrence}/confirmation")->assertCreated()->json('data.transaction.transaction_id');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson('/api/v1/transactions', [
            'account_id' => $account->account_id, 'category_id' => $expense->category_id, 'transaction_type' => 'EXPENSE',
            'amount' => '100000.00', 'transaction_date' => '2026-11-16 00:00:00',
        ])->assertCreated();

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->deleteJson("/api/v1/transactions/{$incomeTransaction}")->assertConflict();
        $this->assertDatabaseHas('transactions', ['transaction_id' => $incomeTransaction, 'status' => 'COMPLETED']);
        $this->assertDatabaseHas('recurring_occurrences', ['occurrence_id' => $occurrence, 'status' => 'CONFIRMED']);
        $this->travelToLocal('2026-11-16');
        $this->assertEquals(0, app(AccountBalanceService::class)->attachOne($account->fresh())->current_balance);
    }

    public function test_confirmation_rejects_inactive_or_foreign_references(): void
    {
        $this->travelToLocal('2026-11-01');
        [$user, $token] = $this->userWithToken();
        [$other] = $this->userWithToken();
        $account = $this->account($user, '100.00');
        $foreign = $this->account($other, '100.00');
        $category = $this->category($user, 'EXPENSE');
        $occurrence = $this->createOccurrence($token, $account, $category);

        $category->update(['status' => 'INACTIVE']);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$occurrence}/confirmation")->assertUnprocessable();
        $category->update(['status' => 'ACTIVE']);
        $account->update(['status' => 'INACTIVE']);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$occurrence}/confirmation")->assertUnprocessable();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$occurrence}/confirmation", ['account_id' => $foreign->account_id])->assertUnprocessable();
        $this->assertDatabaseHas('recurring_occurrences', ['occurrence_id' => $occurrence, 'status' => 'PENDING']);
    }

    public function test_end_date_limits_occurrences_and_database_enforces_one_active_transaction(): void
    {
        $this->travelToLocal('2026-11-01');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '500.00');
        $category = $this->category($user, 'EXPENSE');
        $schedule = $this->withToken($token)->postJson('/api/v1/recurring-schedules', $this->schedulePayload($account, $category, [
            'frequency' => 'DAILY', 'start_date' => '2026-11-01', 'end_date' => '2026-11-03',
        ]))->assertCreated()->json('data.schedule.schedule_id');
        $this->assertSame(3, RecurringOccurrence::query()->where('schedule_id', $schedule)->count());
        $this->assertSame('COMPLETED', RecurringSchedule::query()->findOrFail($schedule)->status);

        $index = DB::selectOne("SELECT indexdef FROM pg_indexes WHERE schemaname='public' AND indexname='transactions_one_completed_per_occurrence'");
        $this->assertNotNull($index);
        $this->assertStringContainsString("'COMPLETED'", $index->indexdef);
    }

    public function test_forecast_is_read_only_deduplicated_and_does_not_block_real_expense(): void
    {
        $this->travelToLocal('2026-11-12');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '10000000.00');
        $expense = $this->category($user, 'EXPENSE');
        $this->createOccurrence($token, $account, $expense, ['amount' => '5000000.00', 'start_date' => '2026-11-15']);

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson('/api/v1/transactions', [
            'account_id' => $account->account_id, 'category_id' => $expense->category_id, 'transaction_type' => 'EXPENSE',
            'amount' => '8000000.00', 'transaction_date' => '2026-11-12 10:00:00',
        ])->assertCreated();
        $rows = RecurringOccurrence::query()->count();
        $transactions = Transaction::query()->count();

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/recurring-forecasts')
            ->assertOk()->assertJsonPath('data.warnings.0.expected_date', '2026-11-15')
            ->assertJsonPath('data.warnings.0.deficit_amount', '3000000.00');
        $this->assertSame($rows, RecurringOccurrence::query()->count());
        $this->assertSame($transactions, Transaction::query()->count());
    }

    public function test_forecast_computes_virtual_occurrences_and_orders_same_day_income_before_expenses(): void
    {
        $this->travelToLocal('2026-11-12');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '100.00');
        $income = $this->category($user, 'INCOME');
        $expense = $this->category($user, 'EXPENSE');
        $incomeOccurrence = $this->createOccurrence($token, $account, $income, ['amount' => '50.00', 'start_date' => '2026-11-15']);
        $this->createOccurrence($token, $account, $expense, ['amount' => '80.00', 'start_date' => '2026-11-15']);
        $this->createOccurrence($token, $account, $expense, ['amount' => '80.00', 'start_date' => '2026-11-15']);

        RecurringOccurrence::query()->whereKey($incomeOccurrence)->delete();
        $before = RecurringOccurrence::query()->count();
        $this->app['auth']->forgetGuards();
        $response = $this->withToken($token)->getJson('/api/v1/recurring-forecasts')->assertOk()
            ->assertJsonPath('data.warnings.0.deficit_amount', '10.00');
        $events = collect($response->json('data.events'))->where('date', '2026-11-15')->values();
        $this->assertSame('INCOME', $events->first()['type']);
        $this->assertFalse($events->first()['materialized']);
        $this->assertSame($before, RecurringOccurrence::query()->count());
    }

    public function test_forecast_excludes_skipped_and_deduplicates_confirmed_occurrence(): void
    {
        $this->travelToLocal('2026-11-12');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1000.00');
        $expense = $this->category($user, 'EXPENSE');
        $skipped = $this->createOccurrence($token, $account, $expense, ['amount' => '100.00', 'start_date' => '2026-11-15']);
        $confirmed = $this->createOccurrence($token, $account, $expense, ['amount' => '200.00', 'start_date' => '2026-11-16']);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$skipped}/skip")->assertOk();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$confirmed}/confirmation")->assertCreated();

        $this->app['auth']->forgetGuards();
        $events = collect($this->withToken($token)->getJson('/api/v1/recurring-forecasts')->assertOk()->json('data.events'));
        $this->assertFalse($events->contains(fn ($event) => $event['occurrence_id'] === $skipped));
        $this->assertSame(1, $events->where('occurrence_id', $confirmed)->count());
        $this->assertSame('ACTUAL', $events->firstWhere('occurrence_id', $confirmed)['kind']);
    }

    public function test_routes_require_authentication_and_reject_unsupported_methods(): void
    {
        $this->getJson('/api/v1/recurring-schedules')->assertUnauthorized();
        $this->deleteJson('/api/v1/recurring-schedules/1')->assertMethodNotAllowed();
        $this->postJson('/api/v1/recurring-forecasts')->assertMethodNotAllowed();
    }

    public function test_materialization_command_is_executable_and_idempotent(): void
    {
        $this->travelToLocal('2026-11-01');
        [$user] = $this->userWithToken();
        $account = $this->account($user, '1000.00');
        $category = $this->category($user, 'EXPENSE');
        $schedule = RecurringSchedule::query()->create([
            ...$this->schedulePayload($account, $category),
            'next_occurrence' => '2026-11-15',
            'status' => 'ACTIVE',
            'revision' => 1,
        ]);

        $this->assertSame(0, Artisan::call('finmate:materialize-recurring'));
        $count = RecurringOccurrence::query()->where('schedule_id', $schedule->schedule_id)->count();
        $this->assertGreaterThan(0, $count);
        $this->assertSame(0, Artisan::call('finmate:materialize-recurring'));
        $this->assertSame($count, RecurringOccurrence::query()->where('schedule_id', $schedule->schedule_id)->count());
    }

    public function test_internal_scheduler_endpoint_fails_closed_and_rejects_invalid_secret(): void
    {
        config(['services.scheduler.secret' => null]);
        $this->postJson('/api/v1/internal/scheduler/recurring-materialization')
            ->assertServiceUnavailable()
            ->assertJsonPath('success', false);

        config(['services.scheduler.secret' => 'test-scheduler-secret-that-is-long']);
        $this->postJson('/api/v1/internal/scheduler/recurring-materialization')
            ->assertUnauthorized()
            ->assertJsonPath('message', 'Unauthorized.');
        $this->withHeader('X-Scheduler-Secret', 'wrong-secret')
            ->postJson('/api/v1/internal/scheduler/recurring-materialization')
            ->assertUnauthorized();
    }

    public function test_internal_scheduler_materializes_delayed_backlog_idempotently_without_financial_side_effects(): void
    {
        config([
            'services.scheduler.secret' => 'test-scheduler-secret-that-is-long',
            'finmate.recurring_forecast_days' => 1,
        ]);
        $this->travelToLocal('2026-11-01');
        [$user] = $this->userWithToken();
        $account = $this->account($user, '1000.00');
        $category = $this->category($user, 'EXPENSE');
        $schedule = RecurringSchedule::query()->create([
            ...$this->schedulePayload($account, $category, [
                'frequency' => 'DAILY',
                'start_date' => '2026-11-01',
            ]),
            'next_occurrence' => '2026-11-01',
            'status' => 'ACTIVE',
            'revision' => 1,
        ]);
        $initialBalance = $account->initial_balance;
        $initialCurrentBalance = app(AccountBalanceService::class)
            ->attachOne($account->fresh())->current_balance;

        // Simulate a missed deployment invocation and recover on a later day.
        $this->travelToLocal('2026-11-10');
        $first = $this->withHeader('X-Scheduler-Secret', 'test-scheduler-secret-that-is-long')
            ->postJson('/api/v1/internal/scheduler/recurring-materialization')
            ->assertOk()
            ->assertJsonPath('success', true);
        $this->assertGreaterThan(0, $first->json('data.created_count'));
        $count = RecurringOccurrence::query()->where('schedule_id', $schedule->schedule_id)->count();
        $this->assertGreaterThan(0, $count);
        $this->assertDatabaseHas('recurring_occurrences', [
            'schedule_id' => $schedule->schedule_id,
            'occurrence_date' => '2026-11-02',
            'status' => 'PENDING',
        ]);

        $this->withHeader('X-Scheduler-Secret', 'test-scheduler-secret-that-is-long')
            ->postJson('/api/v1/internal/scheduler/recurring-materialization')
            ->assertOk()
            ->assertJsonPath('data.created_count', 0);
        $this->assertSame($count, RecurringOccurrence::query()->where('schedule_id', $schedule->schedule_id)->count());
        $this->assertDatabaseCount('transactions', 0);
        $this->assertSame($initialBalance, $account->fresh()->initial_balance);
        $this->assertSame(
            $initialCurrentBalance,
            app(AccountBalanceService::class)->attachOne($account->fresh())->current_balance,
        );
    }


    #[\PHPUnit\Framework\Attributes\DataProvider('recCreateCoreCases')]
    public function test_rec_create_core(string $field, mixed $value, bool $omit, bool $valid): void
    {
        $this->travelToLocal('2026-11-15');
        [$user, $token] = $this->userWithToken();
        [$other] = $this->userWithToken();
        $account = $this->account($user, '1000000.00');
        $second = $this->account($user, '500000.00', 'SAVINGS');
        $foreign = $this->account($other, '1000000.00');
        $expense = $this->category($user, 'EXPENSE');
        $income = $this->category($user, 'INCOME');
        $payload = $this->schedulePayload($account, $expense, [
            'name' => 'Tiền thuê nhà', 'amount' => '100000', 'start_date' => '2026-11-20', 'end_date' => null,
        ]);
        $inactive = $this->account($user, '1000000.00');
        $inactive->update(['status' => 'INACTIVE']);
        $foreignCategory = $this->category($other, 'EXPENSE');
        $inactiveCategory = $this->category($user, 'EXPENSE');
        $inactiveCategory->update(['status' => 'INACTIVE']);
        if ($omit) {
            unset($payload[$field]);
        } else {
            $payload[$field] = match ($value) {
                '@A1' => $account->account_id,
                '@B1' => $foreign->account_id,
                '@inactiveAccount' => $inactive->account_id,
                '@expense' => $expense->category_id,
                '@foreignCategory' => $foreignCategory->category_id,
                '@income' => $income->category_id,
                '@inactiveCategory' => $inactiveCategory->category_id,
                '@B' => $other->user_id,
                default => $value,
            };
        }
        if ($field === 'transaction_type' && $value === 'INCOME') {
            $payload['category_id'] = $income->category_id;
        }

        $snapshot = static fn (string $table) => DB::table($table)->orderByRaw('1')->get()->toArray();
        $tables = ['recurring_schedules', 'recurring_occurrences', 'transactions', 'accounts', 'categories'];
        $before = [];
        foreach ($tables as $table) {
            $before[$table] = $snapshot($table);
        }
        $balance = static fn (Account $a) => app(AccountBalanceService::class)->attachOne($a->fresh())->current_balance;
        $balances = array_map($balance, [$account, $second, $foreign]);
        $response = $this->withToken($token)->postJson('/api/v1/recurring-schedules', $payload);

        if (! $valid) {
            $response->assertUnprocessable()->assertJsonValidationErrors([$field]);
            foreach ($tables as $table) {
                $this->assertEquals($before[$table], $snapshot($table), $table);
            }
        } else {
            $response->assertCreated();
            $id = $response->json('data.schedule.schedule_id');
            $this->assertNotNull($id);
            $this->assertDatabaseCount('recurring_schedules', count($before['recurring_schedules']) + 1);
            $this->assertDatabaseHas('recurring_schedules', ['schedule_id' => $id, ...$payload]);
            $this->assertEquals($before['transactions'], $snapshot('transactions'));
            $this->assertEquals($before['accounts'], $snapshot('accounts'));
            $this->assertEquals($before['categories'], $snapshot('categories'));
            $this->assertEquals($before['recurring_schedules'], DB::table('recurring_schedules')->where('schedule_id', '!=', $id)->orderByRaw('1')->get()->toArray());
            $this->assertEquals($before['recurring_occurrences'], DB::table('recurring_occurrences')->where('schedule_id', '!=', $id)->orderByRaw('1')->get()->toArray());
            $dates = [];
            foreach (RecurringOccurrence::query()->where('schedule_id', $id)->get() as $occurrence) {
                $this->assertSame('PENDING', $occurrence->status);
                $date = CarbonImmutable::parse($occurrence->occurrence_date);
                $anchor = CarbonImmutable::parse($payload['start_date'])->startOfDay();
                $this->assertGreaterThanOrEqual($anchor->toDateString(), $date->toDateString());
                $this->assertTrue(match ($payload['frequency']) {
                    'DAILY' => true,
                    'WEEKLY' => $date->dayOfWeek === $anchor->dayOfWeek,
                    'MONTHLY' => $date->day === $anchor->day,
                    'YEARLY' => $date->format('m-d') === $anchor->format('m-d'),
                });
                if (! empty($payload['end_date'])) {
                    $this->assertLessThanOrEqual($payload['end_date'], $date->toDateString());
                }
                $dates[] = $date->toDateString();
            }
            $this->assertSame(count($dates), count(array_unique($dates)));
        }
        $this->assertSame($balances, array_map($balance, [$account, $second, $foreign]));
    }

    public static function recCreateCoreCases(): array
    {
        return [
            'TC-IT-REC-001' => ['name', 'A', false, true],
            'TC-IT-REC-002' => ['name', str_repeat('A', 100), false, true],
            'TC-IT-REC-003' => ['name', null, true, false],
            'TC-IT-REC-004' => ['name', '', false, false],
            'TC-IT-REC-005' => ['name', str_repeat('A', 101), false, false],
            'TC-IT-REC-011' => ['transaction_type', 'INCOME', false, true],
            'TC-IT-REC-012' => ['transaction_type', 'EXPENSE', false, true],
            'TC-IT-REC-013' => ['transaction_type', 'TRANSFER', false, false],
            'TC-IT-REC-014' => ['transaction_type', null, true, false],
            'TC-IT-REC-020' => ['amount', '0.01', false, true],
            'TC-IT-REC-021' => ['amount', '9999999999999.99', false, true],
            'TC-IT-REC-022' => ['amount', 0, false, false],
            'TC-IT-REC-023' => ['amount', -1, false, false],
            'TC-IT-REC-024' => ['amount', '0.001', false, false],
            'TC-IT-REC-025' => ['amount', '10000000000000', false, false],
            'TC-IT-REC-026' => ['amount', null, true, false],
            'TC-IT-REC-037' => ['account_id', '@A1', false, true],
            'TC-IT-REC-038' => ['account_id', 0, false, false],
            'TC-IT-REC-039' => ['account_id', '@B1', false, false],
            'TC-IT-REC-040' => ['account_id', '@inactiveAccount', false, false],
            'TC-IT-REC-041' => ['account_id', null, true, false],
            'TC-IT-REC-049' => ['category_id', '@expense', false, true],
            'TC-IT-REC-050' => ['category_id', 0, false, false],
            'TC-IT-REC-051' => ['category_id', '@foreignCategory', false, false],
            'TC-IT-REC-052' => ['category_id', '@income', false, false],
            'TC-IT-REC-053' => ['category_id', '@inactiveCategory', false, false],
            'TC-IT-REC-054' => ['category_id', null, true, false],
            'TC-IT-REC-062' => ['frequency', 'DAILY', false, true],
            'TC-IT-REC-063' => ['frequency', 'WEEKLY', false, true],
            'TC-IT-REC-064' => ['frequency', 'MONTHLY', false, true],
            'TC-IT-REC-065' => ['frequency', 'YEARLY', false, true],
            'TC-IT-REC-066' => ['frequency', 'HOURLY', false, false],
            'TC-IT-REC-067' => ['frequency', null, true, false],
            'TC-IT-REC-072' => ['start_date', '2026-11-20', false, true],
            'TC-IT-REC-073' => ['start_date', null, true, false],
            'TC-IT-REC-074' => ['start_date', 'abc', false, false],
            'TC-IT-REC-082' => ['end_date', null, true, true],
            'TC-IT-REC-084' => ['end_date', '2026-11-20', false, true],
            'TC-IT-REC-085' => ['end_date', '2026-11-21', false, true],
            'TC-IT-REC-086' => ['end_date', '2026-11-19', false, false],
            'TC-IT-REC-087' => ['end_date', 'abc', false, false],
            'TC-IT-REC-091' => ['status', 'PAUSED', false, false],
            'TC-IT-REC-092' => ['next_occurrence', '2026-11-25', false, false],
            'TC-IT-REC-093' => ['revision', 99, false, false],
            'TC-IT-REC-094' => ['schedule_id', 999999, false, false],
            'TC-IT-REC-095' => ['user_id', '@B', false, false],
        ];
    }


    #[\PHPUnit\Framework\Attributes\DataProvider('recAuthCases')]
    public function test_rec_authentication(?string $token): void
    {
        [$user] = $this->userWithToken();
        $this->travelToLocal('2026-11-15');
        $this->recSeedSchedule($user, 'DAILY', '2026-11-15');
        $snapshot = static fn () => array_map(static fn ($table) => DB::table($table)->orderByRaw('1')->get()->toArray(), ['recurring_schedules', 'recurring_occurrences', 'transactions', 'accounts']);
        $before = $snapshot();
        if ($token !== null) {
            $this->withToken($token);
        }
        $response = $this->getJson('/api/v1/recurring-schedules')->assertUnauthorized();
        $this->assertNull($response->json('data.schedules'));
        $this->assertEquals($before, $snapshot());
    }

    public static function recAuthCases(): array
    {
        return [
            'TC-IT-REC-096' => [null],
            'TC-IT-REC-097' => ['invalid-token'],
        ];
    }

    private function recSeedSchedule(User $user, string $frequency, string $anchor, ?string $end = null): RecurringSchedule
    {
        return RecurringSchedule::query()->create([
            ...$this->schedulePayload($this->account($user, '1000000.00'), $this->category($user, 'EXPENSE'), [
                'name' => 'Tiền thuê nhà', 'amount' => '100000', 'frequency' => $frequency,
                'start_date' => $anchor, 'end_date' => $end,
            ]),
            'next_occurrence' => $anchor, 'status' => 'ACTIVE', 'revision' => 1,
        ]);
    }

    private function recAssertMaterialized(RecurringSchedule $schedule, array $expected): void
    {
        $rows = RecurringOccurrence::query()->where('schedule_id', $schedule->schedule_id)->orderBy('occurrence_date')->get();
        $this->assertSame($expected, $rows->map(fn ($row) => CarbonImmutable::parse($row->occurrence_date)->toDateString())->all());
        foreach ($rows as $row) {
            $this->assertSame('PENDING', $row->status);
        }
    }

    #[\PHPUnit\Framework\Attributes\DataProvider('recMaterializationCases')]
    public function test_rec_materialization(string $frequency, string $anchor, string $through, ?string $end, array $expected): void
    {
        [$user] = $this->userWithToken();
        $schedule = $this->recSeedSchedule($user, $frequency, $anchor, $end);
        $account = Account::query()->findOrFail($schedule->account_id);
        $balance = app(AccountBalanceService::class)->attachOne($account)->current_balance;
        $count = Transaction::query()->count();
        $created = app(\App\Services\OccurrenceMaterializationService::class)->materializeForUser($user->user_id, CarbonImmutable::parse($through, config('finmate.business_timezone')));
        $this->assertSame(count($expected), $created);
        $this->recAssertMaterialized($schedule, $expected);
        $this->assertSame($count, Transaction::query()->count());
        $this->assertSame($balance, app(AccountBalanceService::class)->attachOne($account->fresh())->current_balance);
    }

    public static function recMaterializationCases(): array
    {
        return [
            'TC-IT-REC-098' => ['DAILY', '2026-01-01', '2026-01-05', null, ['2026-01-01', '2026-01-02', '2026-01-03', '2026-01-04', '2026-01-05']],
            'TC-IT-REC-099' => ['WEEKLY', '2026-01-01', '2026-01-31', null, ['2026-01-01', '2026-01-08', '2026-01-15', '2026-01-22', '2026-01-29']],
            'TC-IT-REC-100' => ['MONTHLY', '2026-01-15', '2026-03-31', null, ['2026-01-15', '2026-02-15', '2026-03-15']],
            'TC-IT-REC-101' => ['YEARLY', '2026-01-15', '2028-12-31', null, ['2026-01-15', '2027-01-15', '2028-01-15']],
            'TC-IT-REC-102' => ['DAILY', '2026-01-05', '2026-01-04', null, []],
            'TC-IT-REC-103' => ['DAILY', '2026-01-01', '2026-01-05', '2026-01-03', ['2026-01-01', '2026-01-02', '2026-01-03']],
            'TC-IT-REC-105' => ['MONTHLY', '2026-01-31', '2026-05-31', null, ['2026-01-31', '2026-02-28', '2026-03-31', '2026-04-30', '2026-05-31']],
            'TC-IT-REC-106' => ['YEARLY', '2024-02-29', '2028-12-31', null, ['2024-02-29', '2025-02-28', '2026-02-28', '2027-02-28', '2028-02-29']],
            'TC-IT-REC-107' => ['DAILY', '2026-11-15', '2026-11-15', null, ['2026-11-15']],
        ];
    }

    #[\PHPUnit\Framework\Attributes\DataProvider('recSchedulerCases')]
    public function test_rec_scheduler_retry(string $anchor, string $today, array $expected): void
    {
        config(['services.scheduler.secret' => 'test-scheduler-secret-that-is-long', 'finmate.recurring_forecast_days' => 1]);
        $this->travelToLocal($today);
        [$user] = $this->userWithToken();
        $schedule = $this->recSeedSchedule($user, 'DAILY', $anchor);
        $count = Transaction::query()->count();
        $this->withHeader('X-Scheduler-Secret', 'test-scheduler-secret-that-is-long')->postJson('/api/v1/internal/scheduler/recurring-materialization')->assertOk()->assertJsonPath('data.created_count', count($expected));
        $this->recAssertMaterialized($schedule, $expected);
        $this->postJson('/api/v1/internal/scheduler/recurring-materialization')->assertOk()->assertJsonPath('data.created_count', 0);
        $this->recAssertMaterialized($schedule, $expected);
        $this->assertSame($count, Transaction::query()->count());
    }

    public static function recSchedulerCases(): array
    {
        return [
            'TC-IT-REC-113' => ['2026-11-15', '2026-11-15', ['2026-11-15', '2026-11-16']],
            'TC-IT-REC-117' => ['2026-11-01', '2026-11-10', array_map(fn ($day) => sprintf('2026-11-%02d', $day), range(1, 11))],
        ];
    }

    public function test_TC_IT_REC_114(): void
    {
        $this->travelToLocal('2026-11-15');
        config(['finmate.recurring_forecast_days' => 1]);
        [$user] = $this->userWithToken();
        $schedule = $this->recSeedSchedule($user, 'DAILY', '2026-11-15');
        $this->assertSame(0, Artisan::call('finmate:materialize-recurring'));
        $this->recAssertMaterialized($schedule, ['2026-11-15', '2026-11-16']);
        $this->assertSame(0, Artisan::call('finmate:materialize-recurring'));
        $this->recAssertMaterialized($schedule, ['2026-11-15', '2026-11-16']);
    }


    #[\PHPUnit\Framework\Attributes\DataProvider('recConfirmCases')]
    public function test_rec_confirm_core(string $scenario): void
    {
        $this->travelToLocal('2026-11-15');
        [$user, $token] = $this->userWithToken();
        [$other] = $this->userWithToken();
        $a = $this->account($user, '1000000.00');
        $b = $this->account($user, '500000.00', 'SAVINGS');
        $foreign = $this->account($other, '1000000.00');
        $category = $this->category($user, 'EXPENSE');
        $otherCategory = $this->category($user, 'EXPENSE');
        $occurrence = $this->createOccurrence($token, $a, $category, [
            'amount' => $scenario === 'insufficient' ? '1000000.01' : '100000',
            'start_date' => '2026-11-15',
        ]);
        $payload = match ($scenario) {
            'type' => ['transaction_type' => 'INCOME'],
            'category' => ['category_id' => $otherCategory->category_id],
            'date' => ['transaction_date' => 'abc'],
            'note' => ['note' => 123],
            'foreign' => ['account_id' => $foreign->account_id],
            'inactiveOverride' => ['account_id' => $b->account_id],
            'override' => ['account_id' => $b->account_id, 'amount' => '150000', 'transaction_date' => '2026-11-14 09:00:00', 'note' => 'Đã trả'],
            default => [],
        };
        if ($scenario === 'inactiveOverride') {
            $b->update(['status' => 'INACTIVE']);
        }
        if ($scenario === 'inactiveSnapshot') {
            $a->update(['status' => 'INACTIVE']);
        }
        if ($scenario === 'inactiveCategory') {
            $category->update(['status' => 'INACTIVE']);
        }
        $balance = static fn (Account $account) => app(AccountBalanceService::class)->attachOne($account->fresh())->current_balance;
        $before = array_map($balance, [$a, $b, $foreign]);
        $this->app['auth']->forgetGuards();
        $url = "/api/v1/recurring-occurrences/{$occurrence}/confirmation";
        $response = $this->withToken($token)->postJson($url, $payload);
        if (in_array($scenario, ['success', 'retry', 'differentRetry', 'override'], true)) {
            $response->assertCreated();
            $id = $response->json('data.transaction.transaction_id');
            $this->assertNotNull($id);
            if ($scenario === 'retry' || $scenario === 'differentRetry') {
                $this->app['auth']->forgetGuards();
                $retry = $this->withToken($token)->postJson($url, $scenario === 'retry' ? [] : ['amount' => '120000']);
                if ($scenario === 'retry') {
                    $retry->assertOk()->assertJsonPath('data.transaction.transaction_id', $id);
                } else {
                    $retry->assertConflict();
                }
            }
            $this->assertDatabaseHas('transactions', [
                'transaction_id' => $id, 'recurring_occurrence_id' => $occurrence,
                'status' => 'COMPLETED', 'amount' => $scenario === 'override' ? '150000' : '100000',
                'account_id' => $scenario === 'override' ? $b->account_id : $a->account_id,
            ]);
            $this->assertSame(1, Transaction::query()->where('recurring_occurrence_id', $occurrence)->count());
            $this->assertDatabaseHas('recurring_occurrences', ['occurrence_id' => $occurrence, 'status' => 'CONFIRMED']);
            if ($scenario === 'override') {
                $response->assertJsonPath('data.transaction.note', 'Đã trả');
                $this->assertSame('2026-11-14', CarbonImmutable::parse($response->json('data.transaction.transaction_date'))->toDateString());
                $this->assertEquals(350000, $balance($b));
                $this->assertSame($before[0], $balance($a));
            } else {
                $this->assertEquals(900000, $balance($a));
                $this->assertSame($before[1], $balance($b));
            }
            $this->assertSame($before[2], $balance($foreign));
        } else {
            if ($scenario === 'insufficient') {
                $response->assertConflict();
            } elseif (in_array($scenario, ['type', 'category', 'date', 'note'], true)) {
                $response->assertUnprocessable()->assertJsonValidationErrors([array_key_first($payload)]);
            } else {
                $this->assertContains($response->status(), [403, 404, 409, 422]);
            }
            $this->assertDatabaseHas('recurring_occurrences', ['occurrence_id' => $occurrence, 'status' => 'PENDING']);
            $this->assertDatabaseMissing('transactions', ['recurring_occurrence_id' => $occurrence]);
            $this->assertSame($before, array_map($balance, [$a, $b, $foreign]));
        }
    }

    public static function recConfirmCases(): array
    {
        return [
            'TC-IT-REC-151' => ['success'],
            'TC-IT-REC-157' => ['override'],
            'TC-IT-REC-188' => ['foreign'],
            'TC-IT-REC-189' => ['inactiveOverride'],
            'TC-IT-REC-190' => ['inactiveSnapshot'],
            'TC-IT-REC-192' => ['inactiveCategory'],
            'TC-IT-REC-194' => ['date'],
            'TC-IT-REC-201' => ['note'],
            'TC-IT-REC-207' => ['type'],
            'TC-IT-REC-208' => ['category'],
            'TC-IT-REC-221' => ['insufficient'],
            'TC-IT-REC-230' => ['retry'],
            'TC-IT-REC-233' => ['differentRetry'],
        ];
    }

    #[\PHPUnit\Framework\Attributes\DataProvider('recSchedulerSecurityCases')]
    public function test_rec_scheduler_security(?string $secret, ?string $header, int $status): void
    {
        $this->travelToLocal('2026-11-15');
        [$user] = $this->userWithToken();
        $this->recSeedSchedule($user, 'DAILY', '2026-11-15');
        config(['services.scheduler.secret' => $secret]);
        $snapshot = static fn () => array_map(static fn ($table) => DB::table($table)->orderByRaw('1')->get()->toArray(), ['recurring_schedules', 'recurring_occurrences', 'transactions', 'accounts']);
        $before = $snapshot();
        if ($header !== null) {
            $this->withHeader('X-Scheduler-Secret', $header);
        }
        $this->postJson('/api/v1/internal/scheduler/recurring-materialization')->assertStatus($status);
        $this->assertEquals($before, $snapshot());
    }

    public static function recSchedulerSecurityCases(): array
    {
        return [
            'TC-IT-REC-133' => [null, null, 503],
            'TC-IT-REC-138' => [str_repeat('a', 32), null, 401],
            'TC-IT-REC-139' => [str_repeat('a', 32), str_repeat('a', 31).'b', 401],
        ];
    }


    #[\PHPUnit\Framework\Attributes\DataProvider('recTransitionCases')]
    public function test_rec_occurrence_transition(string $scenario): void
    {
        $this->travelToLocal('2026-11-15');
        [$user, $token] = $this->userWithToken();
        [, $otherToken] = $this->userWithToken();
        $account = $this->account($user, '1000000.00');
        $category = $this->category($user, 'EXPENSE');
        $occurrence = $this->createOccurrence($token, $account, $category, ['amount' => '100000', 'start_date' => '2026-11-15', 'frequency' => 'DAILY']);
        $url = "/api/v1/recurring-occurrences/{$occurrence}";
        $post = function (string $url, string $auth) {
            $this->app['auth']->forgetGuards();
            return $this->withToken($auth)->postJson($url);
        };
        $balance = fn () => app(AccountBalanceService::class)->attachOne($account->fresh())->current_balance;
        $id = null;
        if (in_array($scenario, ['skipConfirmed', 'reopenConfirmed', 'cancel', 'reconfirm'], true)) {
            $id = $post($url.'/confirmation', $token)->assertCreated()->json('data.transaction.transaction_id');
            $this->assertEquals(900000, $balance());
        }
        if ($scenario === 'skipSuppressed') {
            $schedule = RecurringOccurrence::query()->findOrFail($occurrence)->schedule_id;
            $post("/api/v1/recurring-schedules/{$schedule}/pause", $token)->assertOk();
            $occurrence = RecurringOccurrence::query()->where('schedule_id', $schedule)->whereDate('occurrence_date', '2026-11-16')->value('occurrence_id');
            $this->assertNotNull($occurrence);
            $url = "/api/v1/recurring-occurrences/{$occurrence}";
            $this->assertDatabaseHas('recurring_occurrences', ['occurrence_id' => $occurrence, 'status' => 'SUPPRESSED']);
        }
        if (in_array($scenario, ['cancel', 'reconfirm'], true)) {
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->deleteJson("/api/v1/transactions/{$id}")->assertNoContent();
            $this->assertDatabaseHas('transactions', ['transaction_id' => $id, 'status' => 'CANCELLED', 'recurring_occurrence_id' => $occurrence]);
            $this->assertDatabaseHas('recurring_occurrences', ['occurrence_id' => $occurrence, 'status' => 'PENDING']);
            $this->assertEquals(1000000, $balance());
            if ($scenario === 'reconfirm') {
                $new = $post($url.'/confirmation', $token)->assertCreated()->json('data.transaction.transaction_id');
                $this->assertNotSame($id, $new);
                $this->assertDatabaseHas('transactions', ['transaction_id' => $new, 'status' => 'COMPLETED', 'recurring_occurrence_id' => $occurrence]);
                $this->assertSame(1, Transaction::query()->where('recurring_occurrence_id', $occurrence)->where('status', 'COMPLETED')->count());
                $this->assertSame(1, Transaction::query()->where('recurring_occurrence_id', $occurrence)->where('status', 'CANCELLED')->count());
                $this->assertEquals(900000, $balance());
                $this->assertDatabaseHas('recurring_occurrences', ['occurrence_id' => $occurrence, 'status' => 'CONFIRMED']);
            }
            return;
        }
        if ($scenario === 'reopen') {
            $post($url.'/skip', $token)->assertOk()->assertJsonPath('data.occurrence.status', 'SKIPPED');
        }
        [$action, $status, $state] = match ($scenario) {
            'skip' => ['skip', 200, 'SKIPPED'],
            'skipConfirmed' => ['skip', 409, 'CONFIRMED'],
            'skipSuppressed' => ['skip', 409, 'SUPPRESSED'],
            'foreignSkip' => ['skip', 404, 'PENDING'],
            'reopen' => ['reopen', 200, 'PENDING'],
            'reopenConfirmed' => ['reopen', 409, 'CONFIRMED'],
        };
        $before = Transaction::query()->orderBy('transaction_id')->get()->toArray();
        $post($url.'/'.$action, $scenario === 'foreignSkip' ? $otherToken : $token)->assertStatus($status);
        $this->assertDatabaseHas('recurring_occurrences', ['occurrence_id' => $occurrence, 'status' => $state]);
        $this->assertEquals($before, Transaction::query()->orderBy('transaction_id')->get()->toArray());
        $this->assertEquals($id === null ? 1000000 : 900000, $balance());
    }

    public static function recTransitionCases(): array
    {
        return [
            'TC-IT-REC-251' => ['cancel'],
            'TC-IT-REC-253' => ['reconfirm'],
            'TC-IT-REC-266' => ['skip'],
            'TC-IT-REC-270' => ['skipConfirmed'],
            'TC-IT-REC-271' => ['skipSuppressed'],
            'TC-IT-REC-274' => ['foreignSkip'],
            'TC-IT-REC-278' => ['reopen'],
            'TC-IT-REC-282' => ['reopenConfirmed'],
        ];
    }


    #[\PHPUnit\Framework\Attributes\DataProvider('recEditCases')]
    public function test_rec_edit_schedule(string $scenario): void
    {
        $this->travelToLocal('2026-11-01');
        config(['finmate.recurring_forecast_days' => 30]);
        [$user, $token] = $this->userWithToken();
        $a = $this->account($user, '1000000.00');
        $b = $this->account($user, '500000.00', 'SAVINGS');
        $category = $this->category($user, 'EXPENSE');
        $id = $this->withToken($token)->postJson('/api/v1/recurring-schedules', $this->schedulePayload($a, $category, [
            'amount' => '100000', 'frequency' => $scenario === 'weeklyToDaily' ? 'WEEKLY' : 'DAILY', 'start_date' => '2026-11-01',
        ]))->assertCreated()->json('data.schedule.schedule_id');
        $this->travelToLocal('2026-11-15');
        $rows = fn () => RecurringOccurrence::query()->where('schedule_id', $id)->orderBy('occurrence_date');
        $occurrence = $rows()->whereDate('occurrence_date', '2026-11-15')->value('occurrence_id');
        $transaction = null;
        if (in_array($scenario, ['account', 'confirmedAmount'], true)) {
            $this->app['auth']->forgetGuards();
            $transaction = $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$occurrence}/confirmation")->assertCreated()->json('data.transaction.transaction_id');
        }
        $history = $rows()->whereDate('occurrence_date', '<=', '2026-11-15')->get()->toArray();
        $all = $rows()->get()->toArray();
        $schedule = RecurringSchedule::query()->findOrFail($id)->toArray();
        $futureId = $rows()->whereDate('occurrence_date', '2026-11-22')->value('occurrence_id');
        $payload = match ($scenario) {
            'account' => ['account_id' => $b->account_id],
            'type' => ['transaction_type' => 'INCOME'],
            'weekly', 'suppressed', 'retainId' => ['frequency' => 'WEEKLY'],
            'weeklyToDaily' => ['frequency' => 'DAILY'],
            default => ['amount' => '200000'],
        };
        $this->app['auth']->forgetGuards();
        $response = $this->withToken($token)->patchJson("/api/v1/recurring-schedules/{$id}", $payload);
        if ($scenario === 'type') {
            $response->assertUnprocessable()->assertJsonValidationErrors(['transaction_type']);
            $this->assertEquals($schedule, RecurringSchedule::query()->findOrFail($id)->toArray());
            $this->assertEquals($all, $rows()->get()->toArray());
            return;
        }
        $response->assertOk()->assertJsonPath('data.schedule.revision', 2);
        $this->assertEquals($history, $rows()->whereDate('occurrence_date', '<=', '2026-11-15')->get()->toArray());
        if (in_array($scenario, ['weekly', 'suppressed', 'retainId'], true)) {
            $this->assertDatabaseHas('recurring_occurrences', ['schedule_id' => $id, 'occurrence_date' => '2026-11-16', 'status' => 'SUPPRESSED']);
            $this->assertDatabaseHas('recurring_occurrences', ['schedule_id' => $id, 'occurrence_date' => '2026-11-22', 'status' => 'PENDING', 'occurrence_id' => $futureId, 'schedule_revision' => 2]);
        } elseif ($scenario === 'weeklyToDaily') {
            $this->assertSame(1, $rows()->whereDate('occurrence_date', '2026-11-16')->where('status', 'PENDING')->count());
        } elseif ($scenario === 'account') {
            $this->assertDatabaseHas('recurring_occurrences', ['schedule_id' => $id, 'occurrence_date' => '2026-11-16', 'snapshot_account_id' => $b->account_id]);
        } else {
            foreach (['2026-11-14', '2026-11-15'] as $date) {
                $this->assertDatabaseHas('recurring_occurrences', ['schedule_id' => $id, 'occurrence_date' => $date, 'snapshot_amount' => '100000', 'schedule_revision' => 1]);
            }
            $this->assertDatabaseHas('recurring_occurrences', ['schedule_id' => $id, 'occurrence_date' => '2026-11-16', 'snapshot_amount' => '200000', 'schedule_revision' => 2, 'status' => 'PENDING']);
        }
        if ($transaction !== null) {
            $this->assertDatabaseHas('transactions', ['transaction_id' => $transaction, 'account_id' => $a->account_id, 'amount' => '100000', 'status' => 'COMPLETED']);
        }
        $this->assertEquals($transaction === null ? 1000000 : 900000, app(AccountBalanceService::class)->attachOne($a->fresh())->current_balance);
        $this->assertEquals(500000, app(AccountBalanceService::class)->attachOne($b->fresh())->current_balance);
    }

    public static function recEditCases(): array
    {
        return [
            'TC-IT-REC-320' => ['amount'],
            'TC-IT-REC-321' => ['account'],
            'TC-IT-REC-331' => ['revision'],
            'TC-IT-REC-332' => ['today'],
            'TC-IT-REC-333' => ['future'],
            'TC-IT-REC-334' => ['confirmedAmount'],
            'TC-IT-REC-344' => ['weekly'],
            'TC-IT-REC-349' => ['suppressed'],
            'TC-IT-REC-350' => ['retainId'],
            'TC-IT-REC-351' => ['weeklyToDaily'],
            'TC-IT-REC-392' => ['type'],
        ];
    }


    #[\PHPUnit\Framework\Attributes\DataProvider('recPauseCases')]
    public function test_rec_pause_resume(string $scenario): void
    {
        $this->travelToLocal('2026-11-01');
        config(['finmate.recurring_forecast_days' => 30]);
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1000000.00');
        $category = $this->category($user, 'EXPENSE');
        $id = $this->withToken($token)->postJson('/api/v1/recurring-schedules', $this->schedulePayload($account, $category, [
            'amount' => '100000', 'frequency' => 'DAILY', 'start_date' => '2026-11-01',
        ]))->assertCreated()->json('data.schedule.schedule_id');
        $this->travelToLocal('2026-11-15');
        $rows = fn () => RecurringOccurrence::query()->where('schedule_id', $id)->orderBy('occurrence_date');
        $schedule = RecurringSchedule::query()->findOrFail($id);
        $post = function (string $path) use ($token) {
            $this->app['auth']->forgetGuards();
            return $this->withToken($token)->postJson($path);
        };
        $url = "/api/v1/recurring-schedules/{$id}";
        $transactions = Transaction::query()->count();
        if (in_array($scenario, ['completedPause', 'completedResume', 'completedSkip', 'completedReopen'], true)) {
            $schedule->update(['status' => 'COMPLETED']);
        }
        if (in_array($scenario, ['completedPause', 'completedResume'], true)) {
            $before = $schedule->fresh()->toArray();
            $occurrences = $rows()->get()->toArray();
            $post($url.($scenario === 'completedPause' ? '/pause' : '/resume'))->assertConflict();
            $this->assertEquals($before, $schedule->fresh()->toArray());
            $this->assertEquals($occurrences, $rows()->get()->toArray());
            return;
        }
        $transition = in_array($scenario, ['pausedSkip', 'pausedReopen', 'completedSkip', 'completedReopen', 'futureReopen', 'futureScheduler'], true);
        $date = in_array($scenario, ['futureReopen', 'futureScheduler'], true) ? '2026-11-21' : '2026-11-15';
        $occurrence = $rows()->whereDate('occurrence_date', $date)->value('occurrence_id');
        $occUrl = "/api/v1/recurring-occurrences/{$occurrence}";
        if (in_array($scenario, ['pausedReopen', 'completedReopen', 'futureReopen', 'futureScheduler'], true)) {
            $post($occUrl.'/skip')->assertOk();
        }
        $history = $rows()->whereDate('occurrence_date', '<=', '2026-11-15')->get()->toArray();
        if (! in_array($scenario, ['completedSkip', 'completedReopen'], true)) {
            $post($url.'/pause')->assertOk()->assertJsonPath('data.schedule.status', 'PAUSED');
            $this->assertEquals($history, $rows()->whereDate('occurrence_date', '<=', '2026-11-15')->get()->toArray());
            $this->assertSame(0, $rows()->whereDate('occurrence_date', '>', '2026-11-15')->where('status', 'PENDING')->count());
            foreach (range(16, 20) as $day) {
                $this->assertDatabaseHas('recurring_occurrences', ['schedule_id' => $id, 'occurrence_date' => sprintf('2026-11-%02d', $day), 'status' => 'SUPPRESSED', 'suppression_reason' => 'PAUSE']);
            }
        }
        if ($transition) {
            $state = $schedule->fresh()->status;
            $skip = in_array($scenario, ['pausedSkip', 'completedSkip'], true);
            $post($occUrl.($skip ? '/skip' : '/reopen'))->assertOk();
            $this->assertDatabaseHas('recurring_occurrences', ['occurrence_id' => $occurrence, 'status' => $skip ? 'SKIPPED' : 'PENDING']);
            $this->assertSame($state, $schedule->fresh()->status);
        }
        if (in_array($scenario, ['scheduler', 'futureScheduler'], true)) {
            $before = $rows()->get()->toArray();
            $this->travelToLocal('2027-01-14');
            app(\App\Services\OccurrenceMaterializationService::class)->materializeAll();
            $this->assertEquals($before, $rows()->get()->toArray());
        }
        if (in_array($scenario, ['resume', 'gap', 'resumeUnique'], true)) {
            $this->travelToLocal('2026-11-20');
            $post($url.'/resume')->assertOk()->assertJsonPath('data.schedule.status', 'ACTIVE');
            foreach (range(16, 19) as $day) {
                $this->assertDatabaseHas('recurring_occurrences', ['schedule_id' => $id, 'occurrence_date' => sprintf('2026-11-%02d', $day), 'status' => 'SUPPRESSED']);
            }
            $this->assertSame(1, $rows()->whereDate('occurrence_date', '2026-11-20')->count());
            $this->assertDatabaseHas('recurring_occurrences', ['schedule_id' => $id, 'occurrence_date' => '2026-11-20', 'status' => 'PENDING']);
        }
        $this->assertSame($transactions, Transaction::query()->count());
        $this->assertEquals(1000000, app(AccountBalanceService::class)->attachOne($account->fresh())->current_balance);
    }

    public static function recPauseCases(): array
    {
        return [
            'TC-IT-REC-315' => ['pausedReopen'],
            'TC-IT-REC-316' => ['completedReopen'],
            'TC-IT-REC-317' => ['pausedSkip'],
            'TC-IT-REC-318' => ['completedSkip'],
            'TC-IT-REC-427' => ['pause'],
            'TC-IT-REC-428' => ['history'],
            'TC-IT-REC-429' => ['today'],
            'TC-IT-REC-430' => ['suppression'],
            'TC-IT-REC-440' => ['completedPause'],
            'TC-IT-REC-448' => ['scheduler'],
            'TC-IT-REC-453' => ['resume'],
            'TC-IT-REC-454' => ['gap'],
            'TC-IT-REC-455' => ['resumeUnique'],
            'TC-IT-REC-466' => ['completedResume'],
            'TC-IT-REC-492' => ['futureReopen'],
            'TC-IT-REC-493' => ['futureScheduler'],
        ];
    }


    #[\PHPUnit\Framework\Attributes\DataProvider('recPaginationCases')]
    public function test_rec_pagination(string $kind, array $query, int $status, ?string $error, int $page, int $size, bool $twoPages = false): void
    {
        $this->travelToLocal('2026-11-15');
        [$user, $token] = $this->userWithToken();
        [$other] = $this->userWithToken();
        $ids = [];
        foreach ([[$user, 105], [$other, 5]] as [$owner, $count]) {
            if ($kind === 'schedules') {
                $seed = $this->recSeedSchedule($owner, 'DAILY', '2026-11-15');
                for ($i = 0; $i < $count; $i++) {
                    $row = $i === 0 ? $seed : $seed->replicate();
                    if ($i !== 0) {
                        $row->save();
                    }
                    if ($owner->user_id === $user->user_id) {
                        $ids[] = $row->schedule_id;
                    }
                }
            } else {
                $seed = $this->recSeedSchedule($owner, 'DAILY', '2026-11-15');
                app(\App\Services\OccurrenceMaterializationService::class)->materializeForUser($owner->user_id, CarbonImmutable::parse('2026-11-15')->addDays($count - 1));
                if ($owner->user_id === $user->user_id) {
                    $ids = RecurringOccurrence::query()->where('schedule_id', $seed->schedule_id)->orderBy('occurrence_id')->pluck('occurrence_id')->all();
                }
            }
        }
        $key = $kind === 'schedules' ? 'schedule_id' : 'occurrence_id';
        $snapshot = static fn () => array_map(static fn ($table) => DB::table($table)->orderByRaw('1')->get()->toArray(), ['recurring_schedules', 'recurring_occurrences', 'transactions', 'accounts']);
        $before = $snapshot();
        $get = function (array $params) use ($kind, $key, $token) {
            $this->app['auth']->forgetGuards();
            return $this->withToken($token)->getJson('/api/v1/recurring-'.$kind.'?'.http_build_query(['sort' => $key, 'direction' => 'asc', ...$params]));
        };
        $response = $get($query)->assertStatus($status);
        if ($status === 422) {
            $response->assertJsonValidationErrors([$error]);
        } else {
            $assertPage = function ($response, int $number) use ($kind, $key, $ids, $size) {
                $response->assertJsonPath('data.pagination.current_page', $number)->assertJsonPath('data.pagination.per_page', $size)->assertJsonPath('data.pagination.total', 105)->assertJsonPath('data.pagination.last_page', (int) ceil(105 / $size));
                $this->assertSame(array_slice($ids, ($number - 1) * $size, $size), array_column($response->json('data.'.$kind), $key));
            };
            $assertPage($response, $page);
            if ($twoPages) {
                $assertPage($get([...$query, 'page' => 2])->assertOk(), 2);
            }
        }
        $this->assertEquals($before, $snapshot());
    }

    public static function recPaginationCases(): array
    {
        return [
            'TC-IT-REC-537' => ['schedules', [], 200, null, 1, 15],
            'TC-IT-REC-538' => ['schedules', ['page' => 1], 200, null, 1, 15],
            'TC-IT-REC-539' => ['schedules', ['page' => 0], 422, 'page', 1, 15],
            'TC-IT-REC-540' => ['schedules', ['page' => -1], 422, 'page', 1, 15],
            'TC-IT-REC-541' => ['schedules', ['page' => 1.5], 422, 'page', 1, 15],
            'TC-IT-REC-542' => ['schedules', ['page' => 'abc'], 422, 'page', 1, 15],
            'TC-IT-REC-543' => ['schedules', [], 200, null, 1, 15],
            'TC-IT-REC-544' => ['schedules', ['per_page' => 1], 200, null, 1, 1],
            'TC-IT-REC-545' => ['schedules', ['per_page' => 50], 200, null, 1, 50],
            'TC-IT-REC-546' => ['schedules', ['per_page' => 100], 200, null, 1, 100],
            'TC-IT-REC-547' => ['schedules', ['per_page' => 0], 422, 'per_page', 1, 15],
            'TC-IT-REC-548' => ['schedules', ['per_page' => -1], 422, 'per_page', 1, 15],
            'TC-IT-REC-549' => ['schedules', ['per_page' => 101], 422, 'per_page', 1, 15],
            'TC-IT-REC-550' => ['schedules', ['per_page' => 1.5], 422, 'per_page', 1, 15],
            'TC-IT-REC-551' => ['schedules', ['per_page' => 'abc'], 422, 'per_page', 1, 15],
            'TC-IT-REC-552' => ['schedules', ['per_page' => 50, 'page' => 1], 200, null, 1, 50, true],
            'TC-IT-REC-553' => ['schedules', ['per_page' => 50, 'page' => 4], 200, null, 4, 50],
            'TC-IT-REC-621' => ['occurrences', [], 200, null, 1, 15],
            'TC-IT-REC-622' => ['occurrences', ['page' => 1], 200, null, 1, 15],
            'TC-IT-REC-623' => ['occurrences', ['page' => 0], 422, 'page', 1, 15],
            'TC-IT-REC-624' => ['occurrences', ['page' => -1], 422, 'page', 1, 15],
            'TC-IT-REC-625' => ['occurrences', ['page' => 1.5], 422, 'page', 1, 15],
            'TC-IT-REC-626' => ['occurrences', ['page' => 'abc'], 422, 'page', 1, 15],
            'TC-IT-REC-627' => ['occurrences', [], 200, null, 1, 15],
            'TC-IT-REC-628' => ['occurrences', ['per_page' => 1], 200, null, 1, 1],
            'TC-IT-REC-629' => ['occurrences', ['per_page' => 50], 200, null, 1, 50],
            'TC-IT-REC-630' => ['occurrences', ['per_page' => 100], 200, null, 1, 100],
            'TC-IT-REC-631' => ['occurrences', ['per_page' => 0], 422, 'per_page', 1, 15],
            'TC-IT-REC-632' => ['occurrences', ['per_page' => -1], 422, 'per_page', 1, 15],
            'TC-IT-REC-633' => ['occurrences', ['per_page' => 101], 422, 'per_page', 1, 15],
            'TC-IT-REC-634' => ['occurrences', ['per_page' => 1.5], 422, 'per_page', 1, 15],
            'TC-IT-REC-635' => ['occurrences', ['per_page' => 'abc'], 422, 'per_page', 1, 15],
            'TC-IT-REC-636' => ['occurrences', ['per_page' => 50, 'page' => 1], 200, null, 1, 50, true],
            'TC-IT-REC-637' => ['occurrences', ['per_page' => 50, 'page' => 4], 200, null, 4, 50],
        ];
    }

    #[\PHPUnit\Framework\Attributes\DataProvider('recReadCases')]
    public function test_rec_read_ownership(string $scenario): void
    {
        $this->travelToLocal('2026-11-15');
        [$user, $token] = $this->userWithToken();
        [$other] = $this->userWithToken();
        $s1 = $this->recSeedSchedule($user, 'DAILY', '2026-11-15');
        $s2 = $this->recSeedSchedule($user, 'DAILY', '2026-11-16');
        $s3 = $this->recSeedSchedule($other, 'DAILY', '2026-11-16');
        $service = app(\App\Services\OccurrenceMaterializationService::class);
        foreach ([$user, $other] as $owner) {
            $service->materializeForUser($owner->user_id, CarbonImmutable::parse('2026-11-16'));
        }
        $ids = RecurringOccurrence::query()->where('schedule_id', $s1->schedule_id)->orderBy('occurrence_id')->pluck('occurrence_id')->all();
        $foreign = RecurringOccurrence::query()->where('schedule_id', $s3->schedule_id)->value('occurrence_id');
        $snapshot = static fn () => array_map(static fn ($table) => DB::table($table)->orderByRaw('1')->get()->toArray(), ['recurring_schedules', 'recurring_occurrences', 'transactions', 'accounts']);
        $before = $snapshot();
        $url = match ($scenario) {
            'list' => '/api/v1/recurring-schedules?sort=schedule_id&direction=asc',
            'show' => '/api/v1/recurring-schedules/'.$s1->schedule_id,
            'foreignSchedule' => '/api/v1/recurring-schedules/'.$s3->schedule_id,
            'filter' => '/api/v1/recurring-occurrences?schedule_id='.$s1->schedule_id.'&sort=occurrence_id&direction=asc',
            'foreignOccurrence' => '/api/v1/recurring-occurrences/'.$foreign,
        };
        $response = $this->withToken($token)->getJson($url);
        if (in_array($scenario, ['foreignSchedule', 'foreignOccurrence'], true)) {
            $response->assertNotFound();
            $this->assertNull($response->json('data'));
        } else {
            $response->assertOk();
            if ($scenario === 'list') {
                $response->assertJsonPath('data.pagination.total', 2);
                $this->assertSame([$s1->schedule_id, $s2->schedule_id], array_column($response->json('data.schedules'), 'schedule_id'));
            } elseif ($scenario === 'show') {
                $response->assertJsonPath('data.schedule.schedule_id', $s1->schedule_id)->assertJsonPath('data.schedule.name', $s1->name)->assertJsonPath('data.schedule.frequency', 'DAILY')->assertJsonPath('data.schedule.account_id', $s1->account_id);
                $this->assertEquals(100000, $response->json('data.schedule.amount'));
            } else {
                $this->assertSame($ids, array_column($response->json('data.occurrences'), 'occurrence_id'));
            }
        }
        $this->assertEquals($before, $snapshot());
    }

    public static function recReadCases(): array
    {
        return [
            'TC-IT-REC-504' => ['list'],
            'TC-IT-REC-557' => ['show'],
            'TC-IT-REC-560' => ['foreignSchedule'],
            'TC-IT-REC-579' => ['filter'],
            'TC-IT-REC-646' => ['foreignOccurrence'],
        ];
    }


    #[\PHPUnit\Framework\Attributes\DataProvider('recForecastCases')]
    public function test_rec_forecast(string $scenario): void
    {
        $this->travelToLocal('2026-11-15');
        config(['finmate.recurring_forecast_days' => 10]);
        [$user, $token] = $this->userWithToken();
        $initial = in_array($scenario, ['zero', 'deficit', 'ordering'], true) ? '100000' : '1000000';
        $account = $this->account($user, $initial);
        $expense = $this->category($user, 'EXPENSE');
        $income = $this->category($user, 'INCOME');
        $create = fn ($category, $amount, $date) => $this->createOccurrence($token, $account, $category, ['amount' => $amount, 'start_date' => $date, 'end_date' => $date]);
        $post = function ($url, $payload = []) use ($token) {
            $this->app['auth']->forgetGuards();
            return $this->withToken($token)->postJson($url, $payload);
        };
        $snapshot = static fn () => array_map(static fn ($table) => DB::table($table)->orderByRaw('1')->get()->toArray(), ['recurring_schedules', 'recurring_occurrences', 'transactions', 'accounts']);
        $forecast = function () use ($token, $snapshot, $account) {
            $before = $snapshot();
            $balance = app(AccountBalanceService::class)->attachOne($account->fresh())->current_balance;
            $this->app['auth']->forgetGuards();
            $data = $this->withToken($token)->getJson('/api/v1/recurring-forecasts?account_id='.$account->account_id)->assertOk()->json('data');
            $this->assertEquals($before, $snapshot());
            $this->assertSame($balance, app(AccountBalanceService::class)->attachOne($account->fresh())->current_balance);
            $this->assertEquals($balance, $data['accounts'][0]['current_balance']);
            return $data;
        };
        $assertEvents = function (array $data, array $expected, string $balance, array $warnings = []) {
            $this->assertSame($expected, array_map(fn ($event) => [$event['kind'], $event['type'], $event['amount'], $event['date']], $data['events']));
            $this->assertSame($balance, $data['accounts'][0]['projected_balance']);
            $this->assertSame($warnings, array_column($data['warnings'], 'deficit_amount'));
        };
        if ($scenario === 'mixed') {
            $create($income, '200000', '2026-11-20');
            $create($expense, '100000', '2026-11-21');
            $assertEvents($forecast(), [['PROJECTED', 'INCOME', '200000.00', '2026-11-20'], ['PROJECTED', 'EXPENSE', '100000.00', '2026-11-21']], '1100000.00');
            return;
        }
        if ($scenario === 'ordering') {
            $post('/api/v1/transactions', ['account_id' => $account->account_id, 'category_id' => $expense->category_id, 'transaction_type' => 'EXPENSE', 'amount' => '80000', 'transaction_date' => '2026-11-20 09:00:00'])->assertCreated();
            $create($expense, '250000', '2026-11-20');
            $create($income, '200000', '2026-11-20');
            $data = $forecast();
            $assertEvents($data, [['ACTUAL', 'EXPENSE', '80000.00', '2026-11-20'], ['PROJECTED', 'INCOME', '200000.00', '2026-11-20'], ['PROJECTED', 'EXPENSE', '250000.00', '2026-11-20']], '-30000.00', ['30000.00']);
            $this->assertSame(['20000.00', '220000.00', '-30000.00'], array_column($data['events'], 'projected_balance'));
            return;
        }
        if (in_array($scenario, ['virtual', 'dedup'], true)) {
            $schedule = RecurringSchedule::query()->create([...$this->schedulePayload($account, $expense, ['amount' => '100000', 'start_date' => '2026-11-20', 'end_date' => '2026-11-20']), 'next_occurrence' => '2026-11-20', 'status' => 'ACTIVE', 'revision' => 1]);
            $data = $forecast();
            $assertEvents($data, [['PROJECTED', 'EXPENSE', '100000.00', '2026-11-20']], '900000.00');
            $this->assertFalse($data['events'][0]['materialized']);
            if ($scenario === 'virtual') {
                return;
            }
            $post('/api/v1/recurring-occurrences/materialization')->assertOk();
            $id = RecurringOccurrence::query()->where('schedule_id', $schedule->schedule_id)->value('occurrence_id');
            $data = $forecast();
            $assertEvents($data, [['PROJECTED', 'EXPENSE', '100000.00', '2026-11-20']], '900000.00');
            $this->assertSame($id, $data['events'][0]['occurrence_id']);
            $this->assertTrue($data['events'][0]['materialized']);
        } else {
            $amount = match ($scenario) {
                'deficit' => '100000.01',
                'notBlocking' => '1200000',
                default => '100000',
            };
            $id = $create($expense, $amount, '2026-11-20');
        }
        if (in_array($scenario, ['dedup', 'actual'], true)) {
            $post("/api/v1/recurring-occurrences/{$id}/confirmation")->assertCreated();
            $data = $forecast();
            $assertEvents($data, [['ACTUAL', 'EXPENSE', '100000.00', '2026-11-20']], '900000.00');
            $this->assertSame($id, $data['events'][0]['occurrence_id']);
        } elseif ($scenario === 'skipped') {
            $post("/api/v1/recurring-occurrences/{$id}/skip")->assertOk();
            $assertEvents($forecast(), [], '1000000.00');
        } elseif ($scenario === 'zero') {
            $assertEvents($forecast(), [['PROJECTED', 'EXPENSE', '100000.00', '2026-11-20']], '0.00');
        } elseif ($scenario === 'deficit') {
            $assertEvents($forecast(), [['PROJECTED', 'EXPENSE', '100000.01', '2026-11-20']], '-0.01', ['0.01']);
        } elseif ($scenario === 'notBlocking') {
            $assertEvents($forecast(), [['PROJECTED', 'EXPENSE', '1200000.00', '2026-11-20']], '-200000.00', ['200000.00']);
            $post('/api/v1/transactions', ['account_id' => $account->account_id, 'category_id' => $expense->category_id, 'transaction_type' => 'EXPENSE', 'amount' => '200000', 'transaction_date' => CarbonImmutable::parse('2026-11-15 09:00:00', config('finmate.business_timezone'))->utc()->toDateTimeString()])->assertCreated();
            $this->assertEquals(800000, app(AccountBalanceService::class)->attachOne($account->fresh())->current_balance);
        } else {
            $data = $forecast();
            $assertEvents($data, [['PROJECTED', 'EXPENSE', '100000.00', '2026-11-20']], '900000.00');
            $this->assertSame('1000000.00', $data['accounts'][0]['current_balance']);
            if ($scenario === 'readOnly') {
                $this->assertEquals($data, $forecast());
            }
        }
    }

    public static function recForecastCases(): array
    {
        return [
            'TC-IT-REC-659' => ['mixed'],
            'TC-IT-REC-671' => ['zero'],
            'TC-IT-REC-672' => ['deficit'],
            'TC-IT-REC-680' => ['ordering'],
            'TC-IT-REC-694' => ['pending'],
            'TC-IT-REC-695' => ['virtual'],
            'TC-IT-REC-696' => ['dedup'],
            'TC-IT-REC-698' => ['actual'],
            'TC-IT-REC-699' => ['skipped'],
            'TC-IT-REC-725' => ['readOnly'],
            'TC-IT-REC-731' => ['notBlocking'],
        ];
    }


    public function test_TC_IT_REC_765_revoked_token(): void
    {
        [$user, $token] = $this->userWithToken();
        $this->recSeedSchedule($user, 'DAILY', '2026-11-15');
        $user->tokens()->delete();
        $before = DB::table('recurring_schedules')->get()->toArray();
        $this->app['auth']->forgetGuards();
        $response = $this->withToken($token)->getJson('/api/v1/recurring-schedules')->assertUnauthorized();
        $this->assertNull($response->json('data.schedules'));
        $this->assertEquals($before, DB::table('recurring_schedules')->get()->toArray());
    }

    #[\PHPUnit\Framework\Attributes\DataProvider('recResumeEndCases')]
    public function test_rec_resume_end(string $date, array $expected): void
    {
        $this->travelToLocal('2026-11-01');
        config(['finmate.recurring_forecast_days' => 1]);
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1000000');
        $category = $this->category($user, 'EXPENSE');
        $id = $this->withToken($token)->postJson('/api/v1/recurring-schedules', $this->schedulePayload($account, $category, ['frequency' => 'DAILY', 'start_date' => '2026-11-01', 'end_date' => '2026-11-25', 'amount' => '100000']))->assertCreated()->json('data.schedule.schedule_id');
        $this->travelToLocal('2026-11-15');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson("/api/v1/recurring-schedules/{$id}/pause")->assertOk();
        $this->travelToLocal($date);
        config(['finmate.recurring_forecast_days' => 30]);
        $this->app['auth']->forgetGuards();
        $response = $this->withToken($token)->postJson("/api/v1/recurring-schedules/{$id}/resume");
        if ($expected !== []) {
            $response->assertOk();
        }
        $rows = RecurringOccurrence::query()->where('schedule_id', $id)->whereDate('occurrence_date', '>', '2026-11-15')->where('status', 'PENDING')->orderBy('occurrence_date')->get();
        $this->assertSame($expected, $rows->map(fn ($row) => $row->occurrence_date->toDateString())->all());
        $this->assertSame(0, RecurringOccurrence::query()->where('schedule_id', $id)->whereDate('occurrence_date', '>', '2026-11-25')->count());
        $this->assertEquals(1000000, app(AccountBalanceService::class)->attachOne($account->fresh())->current_balance);
    }

    public static function recResumeEndCases(): array
    {
        return [
            'TC-IT-REC-496' => ['2026-11-24', ['2026-11-24', '2026-11-25']],
            'TC-IT-REC-497' => ['2026-11-25', ['2026-11-25']],
            'TC-IT-REC-498' => ['2026-11-26', []],
            'TC-IT-REC-499' => ['2026-12-25', []],
        ];
    }

    #[\PHPUnit\Framework\Attributes\DataProvider('recBacklogReadCases')]
    public function test_rec_backlog_read(bool $materialize): void
    {
        $this->travelToLocal('2026-11-01');
        config(['finmate.recurring_forecast_days' => 1]);
        [$user, $token] = $this->userWithToken();
        $schedule = $this->recSeedSchedule($user, 'DAILY', '2026-11-01');
        $this->travelToLocal('2026-11-15');
        $snapshot = static fn () => array_map(static fn ($table) => DB::table($table)->orderByRaw('1')->get()->toArray(), ['recurring_schedules', 'recurring_occurrences', 'transactions', 'accounts']);
        $get = function () use ($token, $schedule, $snapshot) {
            $before = $snapshot();
            $this->app['auth']->forgetGuards();
            $response = $this->withToken($token)->getJson('/api/v1/recurring-occurrences?schedule_id='.$schedule->schedule_id.'&per_page=100')->assertOk()->json('data');
            $this->assertEquals($before, $snapshot());
            return $response;
        };
        $before = $get();
        if ($materialize) {
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->postJson('/api/v1/recurring-occurrences/materialization')->assertOk();
            $after = $get();
            $this->assertSame(1, collect($after['occurrences'])->where('occurrence_date', '2026-11-15')->count());
        } else {
            $this->assertEquals($before, $get());
        }
    }

    public static function recBacklogReadCases(): array
    {
        return [
            'TC-IT-REC-656' => [true],
            'TC-IT-REC-657' => [false],
        ];
    }


    #[\PHPUnit\Framework\Attributes\DataProvider('recSnapshotCases')]
    public function test_rec_future_snapshot(string $field): void
    {
        $this->travelToLocal('2026-11-01');
        config(['finmate.recurring_forecast_days' => 30]);
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1000000');
        $second = $this->account($user, '500000');
        $category = $this->category($user, 'EXPENSE');
        $secondCategory = $this->category($user, 'EXPENSE');
        $id = $this->withToken($token)->postJson('/api/v1/recurring-schedules', $this->schedulePayload($account, $category, ['frequency' => 'DAILY', 'start_date' => '2026-11-01', 'amount' => '100000']))->assertCreated()->json('data.schedule.schedule_id');
        $this->travelToLocal('2026-11-15');
        $rows = fn () => RecurringOccurrence::query()->where('schedule_id', $id)->orderBy('occurrence_date');
        $history = $rows()->whereDate('occurrence_date', '<=', '2026-11-15')->get()->toArray();
        $transactions = Transaction::query()->count();
        $value = match ($field) {
            'amount' => '200000',
            'account_id' => $second->account_id,
            'category_id' => $secondCategory->category_id,
            'name' => 'Lịch B',
            'frequency' => 'WEEKLY',
            'end_date' => '2026-11-25',
        };
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/recurring-schedules/{$id}", [$field => $value])->assertOk();
        $this->assertEquals($history, $rows()->whereDate('occurrence_date', '<=', '2026-11-15')->get()->toArray());
        $future = $rows()->whereDate('occurrence_date', '>', '2026-11-15')->where('status', 'PENDING')->get();
        $this->assertNotEmpty($future);
        if ($field === 'frequency') {
            $this->assertSame(['2026-11-22', '2026-11-29', '2026-12-06', '2026-12-13'], $future->map(fn ($row) => $row->occurrence_date->toDateString())->all());
        } elseif ($field === 'end_date') {
            $this->assertSame(array_map(fn ($day) => sprintf('2026-11-%02d', $day), range(16, 25)), $future->map(fn ($row) => $row->occurrence_date->toDateString())->all());
        } else {
            foreach ($future as $row) {
                if ($field === 'amount') {
                    $this->assertSame(0, bccomp((string) $value, (string) $row->snapshot_amount, 2));
                } else {
                    $this->assertEquals($value, $row->{'snapshot_'.$field});
                }
            }
        }
        $this->assertSame($transactions, Transaction::query()->count());
        $this->assertEquals(1000000, app(AccountBalanceService::class)->attachOne($account->fresh())->current_balance);
        $this->assertEquals(500000, app(AccountBalanceService::class)->attachOne($second->fresh())->current_balance);
    }

    public static function recSnapshotCases(): array
    {
        return [
            'TC-IT-REC-415' => ['amount'],
            'TC-IT-REC-416' => ['account_id'],
            'TC-IT-REC-417' => ['category_id'],
            'TC-IT-REC-418' => ['name'],
            'TC-IT-REC-419' => ['frequency'],
            'TC-IT-REC-420' => ['end_date'],
        ];
    }


    #[\PHPUnit\Framework\Attributes\DataProvider('recRollbackCases')]
    public function test_rec_fault_rollback(string $scenario): void
    {
        $this->travelToLocal('2026-11-01');
        config(['finmate.recurring_forecast_days' => 30]);
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1000000');
        $category = $this->category($user, 'EXPENSE');
        $id = $this->withToken($token)->postJson('/api/v1/recurring-schedules', $this->schedulePayload($account, $category, ['frequency' => 'DAILY', 'start_date' => '2026-11-01', 'amount' => '100000']))->assertCreated()->json('data.schedule.schedule_id');
        $this->travelToLocal('2026-11-15');
        $schedule = RecurringSchedule::query()->findOrFail($id);
        $occurrence = RecurringOccurrence::query()->where('schedule_id', $id)->whereDate('occurrence_date', '2026-11-15')->firstOrFail();
        $service = app(\App\Services\RecurringScheduleService::class);
        if ($scenario === 'resume') {
            $service->pause($user, $schedule);
            $this->travelToLocal('2026-11-20');
        }
        $snapshot = static fn () => array_map(static fn ($table) => DB::table($table)->orderByRaw('1')->get()->toArray(), ['recurring_schedules', 'recurring_occurrences', 'recurring_schedule_pauses', 'transactions', 'accounts']);
        $before = $snapshot();
        $armed = true;
        $hit = false;
        DB::listen(function (QueryExecuted $query) use (&$armed, &$hit, $scenario): void {
            if (! $armed) {
                return;
            }
            $sql = strtolower($query->sql);
            $match = match ($scenario) {
                'confirm' => str_contains($sql, 'insert into "transactions"'),
                'edit' => str_contains($sql, 'update "recurring_occurrences"') && str_contains($sql, 'snapshot_amount'),
                'resume' => str_contains($sql, 'update "recurring_schedule_pauses"') && str_contains($sql, 'resumed_at'),
            };
            if ($match) {
                $hit = true;
                $armed = false;
                throw new \RuntimeException('REC injected failure after SQL write');
            }
        });
        try {
            match ($scenario) {
                'confirm' => app(\App\Services\TransactionService::class)->confirmOccurrence($user, $occurrence->occurrence_id, []),
                'edit' => $service->update($user, $schedule, ['amount' => '200000']),
                'resume' => $service->resume($user, $schedule),
            };
            $this->fail('Expected injected failure');
        } catch (\RuntimeException $exception) {
            $this->assertSame('REC injected failure after SQL write', $exception->getMessage());
        } finally {
            $armed = false;
        }
        $this->assertTrue($hit, 'Fault injection must reach the intended SQL write');
        $this->assertEquals($before, $snapshot());
        $this->assertEquals(1000000, app(AccountBalanceService::class)->attachOne($account->fresh())->current_balance);
    }

    public static function recRollbackCases(): array
    {
        return [
            'TC-IT-REC-228' => ['confirm'],
            'TC-IT-REC-407' => ['edit'],
            'TC-IT-REC-489' => ['resume'],
        ];
    }


    public function test_TC_IT_REC_123_scheduler_recovers_after_user_failure(): void
    {
        $this->travelToLocal('2026-11-15');
        [$a] = $this->userWithToken();
        [$b] = $this->userWithToken();
        $first = $this->recSeedSchedule($a, 'DAILY', '2026-11-15');
        $second = $this->recSeedSchedule($b, 'DAILY', '2026-11-15');
        $through = CarbonImmutable::parse('2026-11-16', config('finmate.business_timezone'));
        $service = app(\App\Services\OccurrenceMaterializationService::class);
        $armed = true;
        $hit = false;
        DB::listen(function (QueryExecuted $query) use ($second, &$armed, &$hit): void {
            if ($armed && str_contains(strtolower($query->sql), 'insert into "recurring_occurrences"') && in_array($second->schedule_id, $query->bindings, true)) {
                $hit = true;
                $armed = false;
                throw new \RuntimeException('REC scheduler injected failure');
            }
        });
        try {
            $service->materializeAll($through);
            $this->fail('Expected injected scheduler failure');
        } catch (\RuntimeException $exception) {
            $this->assertSame('REC scheduler injected failure', $exception->getMessage());
        } finally {
            $armed = false;
        }
        $this->assertTrue($hit);
        $this->recAssertMaterialized($first, ['2026-11-15', '2026-11-16']);
        $this->recAssertMaterialized($second, []);
        $this->assertSame(2, $service->materializeAll($through));
        foreach ([$first, $second] as $schedule) {
            $this->recAssertMaterialized($schedule, ['2026-11-15', '2026-11-16']);
            $this->assertEquals(1000000, app(AccountBalanceService::class)->attachOne(Account::query()->findOrFail($schedule->account_id))->current_balance);
            $this->assertSame(0, Transaction::query()->where('schedule_id', $schedule->schedule_id)->count());
        }
    }

    #[\PHPUnit\Framework\Attributes\DataProvider('recCreateObservationCases')]
    public function test_rec_create_observation(string $start, ?string $end, string $action): void
    {
        $this->travelToLocal('2026-11-15');
        config(['finmate.recurring_forecast_days' => 30]);
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1000000');
        $category = $this->category($user, 'EXPENSE');
        $response = $this->withToken($token)->postJson('/api/v1/recurring-schedules', $this->schedulePayload($account, $category, ['frequency' => 'DAILY', 'start_date' => $start, 'end_date' => $end, 'amount' => '100000']));
        $id = $response->json('data.schedule.schedule_id');
        $observed = ['create_status' => $response->status()];
        if ($id !== null) {
            $rows = fn () => RecurringOccurrence::query()->where('schedule_id', $id)->orderBy('occurrence_date')->get(['occurrence_date', 'status'])->toArray();
            $observed['before'] = $rows();
            $observed['schedule_before'] = RecurringSchedule::query()->findOrFail($id)->status;
            $this->app['auth']->forgetGuards();
            if ($action === 'pause') {
                $observed['action_status'] = $this->withToken($token)->postJson("/api/v1/recurring-schedules/{$id}/pause")->status();
            } elseif ($action === 'confirm') {
                $occurrence = RecurringOccurrence::query()->where('schedule_id', $id)->value('occurrence_id');
                if ($occurrence !== null) {
                    $observed['action_status'] = $this->withToken($token)->postJson("/api/v1/recurring-occurrences/{$occurrence}/confirmation")->status();
                }
            }
            $observed['after'] = $rows();
            $observed['schedule_after'] = RecurringSchedule::query()->findOrFail($id)->status;
            $observed['transactions'] = Transaction::query()->where('schedule_id', $id)->count();
        }
        fwrite(STDERR, 'REC characterization '.json_encode($observed, JSON_UNESCAPED_UNICODE).PHP_EOL);
        if ($action === 'pause') {
            $this->assertSame(201, $observed['create_status']);
            $this->assertSame(409, $observed['action_status']);
            $this->assertSame('COMPLETED', $observed['schedule_after']);
            $this->assertSame($observed['before'], $observed['after']);
            $this->assertSame(0, $observed['transactions']);
            return;
        }
        if ($action === 'confirm') {
            $this->assertSame(201, $observed['action_status']);
            $this->assertSame(1, $observed['transactions']);
            $this->assertCount(1, $observed['after']);
            $this->assertSame('CONFIRMED', $observed['after'][0]['status']);
            return;
        }
        $this->markTestIncomplete('Characterization: contractual expected not established');
    }

    public static function recCreateObservationCases(): array
    {
        return [
            'TC-IT-REC-146' => ['2026-11-20', '2026-11-20', 'none'],
            'TC-IT-REC-147' => ['2026-11-20', '2026-11-20', 'pause'],
            'TC-IT-REC-148' => ['2026-11-20', '2026-11-20', 'confirm'],
            'TC-IT-REC-149' => ['2026-11-01', null, 'none'],
            'TC-IT-REC-150' => ['2026-11-01', '2026-11-10', 'none'],
        ];
    }


    #[\PHPUnit\Framework\Attributes\DataProvider('recEditObservationCases')]
    public function test_rec_edit_observation(bool $completed, array $payload): void
    {
        $this->travelToLocal('2026-11-15');
        config(['finmate.recurring_forecast_days' => 30]);
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1000000');
        $category = $this->category($user, 'EXPENSE');
        $id = $this->withToken($token)->postJson('/api/v1/recurring-schedules', $this->schedulePayload($account, $category, ['frequency' => 'DAILY', 'start_date' => '2026-11-20', 'end_date' => $completed ? '2026-11-20' : null, 'amount' => '100000']))->assertCreated()->json('data.schedule.schedule_id');
        $schedule = RecurringSchedule::query()->findOrFail($id);
        $this->assertSame($completed ? 'COMPLETED' : 'ACTIVE', $schedule->status);
        $snapshot = fn () => ['schedule' => $schedule->fresh()->toArray(), 'occurrences' => RecurringOccurrence::query()->where('schedule_id', $id)->orderBy('occurrence_date')->get()->toArray()];
        $before = $snapshot();
        $this->app['auth']->forgetGuards();
        $response = $payload === [] ? $this->withToken($token)->call('PATCH', "/api/v1/recurring-schedules/{$id}", [], [], [], ['CONTENT_TYPE' => 'application/json', 'HTTP_ACCEPT' => 'application/json', 'HTTP_AUTHORIZATION' => 'Bearer '.$token], '{}') : $this->withToken($token)->patchJson("/api/v1/recurring-schedules/{$id}", $payload);
        $after = $snapshot();
        $this->assertSame(0, Transaction::query()->where('schedule_id', $id)->count());
        $this->assertEquals(1000000, app(AccountBalanceService::class)->attachOne($account->fresh())->current_balance);
        fwrite(STDERR, 'REC edit characterization '.json_encode(['status' => $response->status(), 'before' => $before, 'after' => $after], JSON_UNESCAPED_UNICODE).PHP_EOL);
        $this->markTestIncomplete('Characterization: contractual expected not established');
    }

    public static function recEditObservationCases(): array
    {
        return [
            'TC-IT-REC-421' => [true, ['name' => 'Lịch B']],
            'TC-IT-REC-422' => [true, ['end_date' => null]],
            'TC-IT-REC-423' => [true, ['end_date' => '2026-12-31']],
            'TC-IT-REC-424' => [false, []],
            'TC-IT-REC-425' => [false, ['amount' => '100000']],
            'TC-IT-REC-426' => [false, ['unknown_field' => 1]],
        ];
    }

    #[\PHPUnit\Framework\Attributes\DataProvider('recConfirmObservationCases')]
    public function test_rec_confirm_observation(array $payload, ?string $retry): void
    {
        $this->travelToLocal('2026-11-15');
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1000000');
        $category = $this->category($user, 'EXPENSE');
        $id = $this->createOccurrence($token, $account, $category, ['amount' => '100000', 'start_date' => '2026-11-15']);
        $url = "/api/v1/recurring-occurrences/{$id}/confirmation";
        $this->app['auth']->forgetGuards();
        if ($retry !== null) {
            $tx = $this->withToken($token)->postJson($url)->assertCreated()->json('data.transaction.transaction_id');
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->patchJson("/api/v1/transactions/{$tx}", ['amount' => '150000'])->assertOk();
            $this->app['auth']->forgetGuards();
            $payload = ['amount' => $retry];
        }
        $response = $this->withToken($token)->postJson($url, $payload);
        $rows = Transaction::query()->where('recurring_occurrence_id', $id)->where('status', 'COMPLETED')->get();
        $this->assertLessThanOrEqual(1, $rows->count());
        foreach ($rows as $row) {
            $this->assertEquals($category->category_id, $row->category_id);
            $this->assertSame('EXPENSE', $row->transaction_type);
        }
        if ($retry !== null) {
            $this->assertCount(1, $rows);
        }
        fwrite(STDERR, 'REC confirm characterization '.json_encode(['status' => $response->status(), 'occurrence' => RecurringOccurrence::query()->findOrFail($id)->toArray(), 'transactions' => $rows->toArray()], JSON_UNESCAPED_UNICODE).PHP_EOL);
        if ($retry !== null) {
            $this->assertContains($response->status(), [200, 409]);
            $this->assertCount(1, $rows);
            $this->assertEquals(150000, $rows->first()->amount);
            $this->assertEquals($tx, $rows->first()->transaction_id);
            $this->assertSame('CONFIRMED', RecurringOccurrence::query()->findOrFail($id)->status);
            $this->assertEquals(850000, app(AccountBalanceService::class)->attachOne($account->fresh())->current_balance);
            return;
        }
        $this->markTestIncomplete('Characterization: contractual expected not established');
    }

    public static function recConfirmObservationCases(): array
    {
        return [
            'TC-IT-REC-260' => [['category_id' => null], null],
            'TC-IT-REC-261' => [['transaction_type' => null], null],
            'TC-IT-REC-262' => [['category_id' => ''], null],
            'TC-IT-REC-263' => [['transaction_type' => ''], null],
            'TC-IT-REC-264' => [[], '100000'],
            'TC-IT-REC-265' => [[], '150000'],
        ];
    }


    #[\PHPUnit\Framework\Attributes\DataProvider('recPauseObservationCases')]
    public function test_rec_pause_observation(string $scenario): void
    {
        $this->travelToLocal('2026-11-15');
        config(['finmate.recurring_forecast_days' => 30]);
        [$user, $token] = $this->userWithToken();
        $schedule = $this->recSeedSchedule($user, 'DAILY', in_array($scenario, ['past', 'pastResume'], true) ? '2026-11-14' : '2026-11-15', match ($scenario) {
            'today' => '2026-11-15',
            'past', 'pastResume' => '2026-11-14',
            'expiredResume' => '2026-11-25',
            default => null,
        });
        $id = $schedule->schedule_id;
        $account = Account::query()->findOrFail($schedule->account_id);
        $url = "/api/v1/recurring-schedules/{$id}";
        $rows = fn () => RecurringOccurrence::query()->where('schedule_id', $id)->orderBy('occurrence_date')->get()->toArray();
        $post = function ($path) use ($token) {
            $this->app['auth']->forgetGuards();
            return $this->withToken($token)->postJson($path);
        };
        $observed = [];
        if (in_array($scenario, ['confirmReopened', 'editReopened', 'expiredResume'], true)) {
            app(\App\Services\OccurrenceMaterializationService::class)->materializeForUser($user->user_id, CarbonImmutable::parse('2026-11-21', config('finmate.business_timezone')));
            if ($scenario !== 'expiredResume') {
                $occ = RecurringOccurrence::query()->where('schedule_id', $id)->whereDate('occurrence_date', '2026-11-21')->value('occurrence_id');
                $post("/api/v1/recurring-occurrences/{$occ}/skip")->assertOk();
            }
        }
        $observed['before'] = $rows();
        $observed['pause'] = $post($url.'/pause')->status();
        if (in_array($scenario, ['confirmReopened', 'editReopened'], true)) {
            $post("/api/v1/recurring-occurrences/{$occ}/reopen")->assertOk();
            if ($scenario === 'confirmReopened') {
                $observed['action'] = $post("/api/v1/recurring-occurrences/{$occ}/confirmation")->status();
            } else {
                $this->app['auth']->forgetGuards();
                $observed['action'] = $this->withToken($token)->patchJson($url, ['amount' => '200000'])->status();
            }
        } elseif (in_array($scenario, ['pastResume', 'expiredResume'], true)) {
            $this->travelToLocal($scenario === 'pastResume' ? '2026-11-20' : '2026-11-26');
            $observed['resume'] = $post($url.'/resume')->status();
        }
        $observed['after'] = $rows();
        $observed['schedule'] = $schedule->fresh()->toArray();
        $observed['balance'] = app(AccountBalanceService::class)->attachOne($account->fresh())->current_balance;
        $observed['transactions'] = Transaction::query()->where('schedule_id', $id)->get()->toArray();
        if ($scenario !== 'confirmReopened') {
            $this->assertEmpty($observed['transactions']);
            $this->assertEquals(1000000, $observed['balance']);
        }
        if (in_array($scenario, ['today', 'past', 'pastResume', 'expiredResume'], true)) {
            $this->assertSame(0, RecurringOccurrence::query()->where('schedule_id', $id)->whereDate('occurrence_date', '>', $schedule->end_date->toDateString())->count());
        }
        if (in_array($scenario, ['today', 'past', 'pastResume'], true)) {
            $this->assertSame(1, RecurringOccurrence::query()->where('schedule_id', $id)->whereDate('occurrence_date', $schedule->end_date->toDateString())->count());
        }
        fwrite(STDERR, 'REC pause characterization '.json_encode($observed, JSON_UNESCAPED_UNICODE).PHP_EOL);
        if (in_array($scenario, ['today', 'past', 'pastResume', 'expiredResume'], true)) {
            $this->assertSame(200, $observed['pause']);
            if (in_array($scenario, ['pastResume', 'expiredResume'], true)) {
                $this->assertSame(200, $observed['resume']);
            }
            $due = $scenario === 'past' || $scenario === 'pastResume' ? '2026-11-14' : '2026-11-15';
            $kept = array_values(array_filter($observed['after'], static fn ($row) => substr($row['occurrence_date'], 0, 10) === $due));
            $this->assertCount(1, $kept);
            $this->assertSame('PENDING', $kept[0]['status']);
            return;
        }
        $this->markTestIncomplete('Characterization: contractual expected not established');
    }

    public static function recPauseObservationCases(): array
    {
        return [
            'TC-IT-REC-494' => ['confirmReopened'],
            'TC-IT-REC-495' => ['editReopened'],
            'TC-IT-REC-500' => ['expiredResume'],
            'TC-IT-REC-501' => ['today'],
            'TC-IT-REC-502' => ['past'],
            'TC-IT-REC-503' => ['pastResume'],
        ];
    }

    #[\PHPUnit\Framework\Attributes\DataProvider('recReadObservationCases')]
    public function test_rec_read_observation(bool $dateFilter): void
    {
        $this->travelToLocal('2026-11-15');
        [$user, $token] = $this->userWithToken();
        $schedule = $this->recSeedSchedule($user, 'DAILY', '2026-11-14');
        if ($dateFilter) {
            app(\App\Services\OccurrenceMaterializationService::class)->materializeForUser($user->user_id, CarbonImmutable::parse('2026-11-16', config('finmate.business_timezone')));
        }
        $snapshot = static fn () => array_map(static fn ($table) => DB::table($table)->orderByRaw('1')->get()->toArray(), ['recurring_schedules', 'recurring_occurrences', 'transactions', 'accounts']);
        $before = $snapshot();
        $response = $this->withToken($token)->getJson('/api/v1/recurring-occurrences?schedule_id='.$schedule->schedule_id.($dateFilter ? '&date_to=2026-11-15' : ''));
        $this->assertEquals($before, $snapshot());
        fwrite(STDERR, 'REC read characterization '.json_encode(['status' => $response->status(), 'data' => $response->json()], JSON_UNESCAPED_UNICODE).PHP_EOL);
        $this->markTestIncomplete('Characterization: contractual expected not established');
    }

    public static function recReadObservationCases(): array
    {
        return [
            'TC-IT-REC-593' => [true],
            'TC-IT-REC-655' => [false],
        ];
    }


    #[\PHPUnit\Framework\Attributes\DataProvider('recForecastObservationCases')]
    public function test_rec_forecast_observation(string $scenario): void
    {
        $this->travelToLocal('2026-11-15');
        config(['finmate.recurring_forecast_days' => 10]);
        [$user, $token] = $this->userWithToken();
        $account = $this->account($user, '1000000');
        $expense = $this->category($user, 'EXPENSE');
        $income = $this->category($user, 'INCOME');
        $service = app(\App\Services\OccurrenceMaterializationService::class);
        $seed = function ($category, $amount, $date) use ($account) {
            return RecurringSchedule::query()->create([...$this->schedulePayload($account, $category, ['amount' => $amount, 'start_date' => $date, 'end_date' => $date]), 'next_occurrence' => $date, 'status' => 'ACTIVE', 'revision' => 1]);
        };
        $snapshot = static fn () => array_map(static fn ($table) => DB::table($table)->orderByRaw('1')->get()->toArray(), ['recurring_schedules', 'recurring_occurrences', 'transactions', 'accounts']);
        $forecast = function (bool $filter = true) use ($token, $account, $snapshot) {
            $before = $snapshot();
            $this->app['auth']->forgetGuards();
            $response = $this->withToken($token)->getJson('/api/v1/recurring-forecasts'.($filter ? '?account_id='.$account->account_id : ''));
            $this->assertEquals($before, $snapshot());
            return ['status' => $response->status(), 'data' => $response->json('data')];
        };
        $observed = [];
        if (in_array($scenario, ['actualReverse', 'actualForward'], true)) {
            $items = [[$expense, '100000', '2026-11-20 15:00:00'], [$income, '200000', '2026-11-20 09:00:00']];
            if ($scenario === 'actualForward') {
                $items = array_reverse($items);
            }
            foreach ($items as [$category, $amount, $date]) {
                $this->app['auth']->forgetGuards();
                $this->withToken($token)->postJson('/api/v1/transactions', ['account_id' => $account->account_id, 'category_id' => $category->category_id, 'transaction_type' => $category->category_type, 'amount' => $amount, 'transaction_date' => $date])->assertCreated();
            }
            $observed = $forecast();
            $this->assertEquals(1100000, $observed['data']['accounts'][0]['projected_balance']);
        } elseif (in_array($scenario, ['warningVirtual', 'warningMaterialized', 'warningReverse'], true)) {
            $amounts = $scenario === 'warningReverse' ? ['500000', '600000'] : ['600000', '500000'];
            foreach ($amounts as $amount) {
                $seed($expense, $amount, '2026-11-20');
            }
            $observed['virtual'] = $forecast();
            $this->assertEquals(-100000, $observed['virtual']['data']['accounts'][0]['projected_balance']);
            if ($scenario === 'warningMaterialized') {
                $service->materializeForUser($user->user_id);
                $observed['materialized'] = $forecast();
                $this->assertEquals(-100000, $observed['materialized']['data']['accounts'][0]['projected_balance']);
            }
        } else {
            $overdue = in_array($scenario, ['overdueExpense', 'overdueIncome'], true);
            $seed($scenario === 'overdueIncome' ? $income : $expense, '100000', $overdue ? '2026-11-14' : '2026-11-20');
            if ($scenario !== 'inactiveVirtual') {
                $service->materializeForUser($user->user_id);
            }
            if (! $overdue) {
                $account->update(['status' => 'INACTIVE']);
            }
            $observed = $forecast($scenario === 'inactiveFilter' || $overdue);
        }
        fwrite(STDERR, 'REC forecast characterization '.json_encode($observed, JSON_UNESCAPED_UNICODE).PHP_EOL);
        if (in_array($scenario, ['warningVirtual', 'warningMaterialized', 'warningReverse'], true)) {
            foreach ($observed as $result) {
                $this->assertSame(200, $result['status']);
                $this->assertCount(2, $result['data']['events']);
                $this->assertCount(1, $result['data']['warnings']);
                $this->assertEquals(100000, $result['data']['warnings'][0]['deficit_amount']);
                $this->assertEquals(-100000, $result['data']['warnings'][0]['projected_balance']);
            }
            return;
        }
        if (in_array($scenario, ['actualReverse', 'actualForward'], true)) {
            $this->assertSame(200, $observed['status']);
            $events = $observed['data']['events'];
            $this->assertCount(2, $events);
            $this->assertSame(['ACTUAL', 'ACTUAL'], array_column($events, 'kind'));
            $this->assertEqualsCanonicalizing(['100000.00', '200000.00'], array_column($events, 'amount'));
            $this->assertEquals(1100000, $observed['data']['accounts'][0]['projected_balance']);
            return;
        }
        if (in_array($scenario, ['overdueExpense', 'overdueIncome', 'inactiveFilter', 'inactiveVirtual', 'inactivePending'], true)) {
            $this->assertSame(200, $observed['status']);
            $this->assertEquals(1000000, app(AccountBalanceService::class)->attachOne($account->fresh())->current_balance);
            $this->assertSame(0, Transaction::query()->where('account_id', $account->account_id)->count());
            $events = $observed['data']['events'];
            $this->assertLessThanOrEqual(1, count($events));
            foreach ($events as $event) {
                $this->assertSame('PROJECTED', $event['kind']);
                $this->assertEquals($account->account_id, $event['account_id']);
                $this->assertEquals(100000, $event['amount']);
            }
            // Inclusion of overdue/inactive events has no contractual oracle yet.
            $this->markTestIncomplete('Invariants verified; inclusion policy requires specification');
        }
        $this->markTestIncomplete('Characterization: contractual expected not established');
    }

    public static function recForecastObservationCases(): array
    {
        return [
            'TC-IT-REC-751' => ['actualReverse'],
            'TC-IT-REC-752' => ['actualForward'],
            'TC-IT-REC-753' => ['overdueExpense'],
            'TC-IT-REC-754' => ['overdueIncome'],
            'TC-IT-REC-755' => ['inactivePending'],
            'TC-IT-REC-756' => ['inactiveFilter'],
            'TC-IT-REC-757' => ['inactiveVirtual'],
            'TC-IT-REC-758' => ['warningVirtual'],
            'TC-IT-REC-759' => ['warningMaterialized'],
            'TC-IT-REC-760' => ['warningReverse'],
        ];
    }

    private function createOccurrence(string $token, Account $account, Category $category, array $overrides = []): int
    {
        $this->app['auth']->forgetGuards();
        $schedule = $this->withToken($token)->postJson('/api/v1/recurring-schedules', $this->schedulePayload($account, $category, $overrides))->assertCreated();

        return RecurringOccurrence::query()->where('schedule_id', $schedule->json('data.schedule.schedule_id'))->where('status', 'PENDING')->orderBy('occurrence_date')->value('occurrence_id');
    }

    private function schedulePayload(Account $account, Category $category, array $overrides = []): array
    {
        return array_merge([
            'account_id' => $account->account_id, 'category_id' => $category->category_id,
            'name' => 'Tiền nhà', 'transaction_type' => $category->category_type,
            'amount' => '50.00', 'frequency' => 'MONTHLY', 'start_date' => '2026-11-15',
        ], $overrides);
    }

    private function travelToLocal(string $date): void
    {
        CarbonImmutable::setTestNow(CarbonImmutable::parse($date.' 12:00:00', config('finmate.business_timezone')));
    }

    private function userWithToken(): array
    {
        $user = User::factory()->create();

        return [$user, $user->createToken('test')->plainTextToken];
    }

    private function account(User $user, string $balance, string $type = 'REGULAR'): Account
    {
        return Account::query()->create(['user_id' => $user->user_id, 'account_name' => fake()->unique()->word(), 'account_type' => $type, 'bank_name' => 'Bank', 'bank_account_number' => fake()->unique()->numerify('########'), 'initial_balance' => $balance, 'status' => 'ACTIVE']);
    }

    private function category(User $user, string $type): Category
    {
        return Category::query()->create(['user_id' => $user->user_id, 'category_name' => fake()->unique()->word(), 'category_type' => $type, 'status' => 'ACTIVE']);
    }
}
