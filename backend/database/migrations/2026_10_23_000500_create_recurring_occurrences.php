<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('recurring_schedules', function (Blueprint $table): void {
            $table->unsignedInteger('revision')->default(1);
        });

        Schema::create('recurring_occurrences', function (Blueprint $table): void {
            $table->id('occurrence_id');
            $table->unsignedBigInteger('schedule_id');
            $table->date('occurrence_date');
            $table->string('status', 20)->default('PENDING');
            $table->string('suppression_reason', 30)->nullable();
            $table->unsignedInteger('schedule_revision');
            $table->string('snapshot_name', 100);
            $table->string('snapshot_type', 20);
            $table->decimal('snapshot_amount', 15, 2);
            $table->unsignedBigInteger('snapshot_account_id');
            $table->unsignedBigInteger('snapshot_category_id');
            $table->timestamps();

            $table->unique(['schedule_id', 'occurrence_date'], 'recurring_occurrences_schedule_date_unique');
            $table->index(['status', 'occurrence_date'], 'recurring_occurrences_status_date_index');
            $table->foreign('schedule_id')->references('schedule_id')->on('recurring_schedules');
            $table->foreign('snapshot_account_id')->references('account_id')->on('accounts');
            $table->foreign('snapshot_category_id')->references('category_id')->on('categories');
        });

        DB::statement("ALTER TABLE public.recurring_occurrences ADD CONSTRAINT recurring_occurrences_status_check CHECK (status IN ('PENDING', 'CONFIRMED', 'SKIPPED', 'SUPPRESSED'))");
        DB::statement("ALTER TABLE public.recurring_occurrences ADD CONSTRAINT recurring_occurrences_suppression_check CHECK ((status = 'SUPPRESSED' AND suppression_reason IN ('PAUSE', 'SCHEDULE_EDIT')) OR (status <> 'SUPPRESSED' AND suppression_reason IS NULL))");
        DB::statement("ALTER TABLE public.recurring_occurrences ADD CONSTRAINT recurring_occurrences_type_check CHECK (snapshot_type IN ('INCOME', 'EXPENSE'))");
        DB::statement('ALTER TABLE public.recurring_occurrences ADD CONSTRAINT recurring_occurrences_amount_check CHECK (snapshot_amount > 0)');

        Schema::create('recurring_schedule_pauses', function (Blueprint $table): void {
            $table->id('pause_id');
            $table->unsignedBigInteger('schedule_id');
            $table->date('paused_at');
            $table->date('resumed_at')->nullable();
            $table->timestamps();
            $table->index(['schedule_id', 'paused_at']);
            $table->foreign('schedule_id')->references('schedule_id')->on('recurring_schedules');
        });
        DB::statement('CREATE UNIQUE INDEX recurring_schedule_one_open_pause ON public.recurring_schedule_pauses (schedule_id) WHERE resumed_at IS NULL');
        DB::statement('ALTER TABLE public.recurring_schedule_pauses ADD CONSTRAINT recurring_schedule_pauses_dates_check CHECK (resumed_at IS NULL OR resumed_at >= paused_at)');

        Schema::table('transactions', function (Blueprint $table): void {
            $table->unsignedBigInteger('recurring_occurrence_id')->nullable();
            $table->foreign('recurring_occurrence_id')->references('occurrence_id')->on('recurring_occurrences');
        });
        DB::statement("CREATE UNIQUE INDEX transactions_one_completed_per_occurrence ON public.transactions (recurring_occurrence_id) WHERE recurring_occurrence_id IS NOT NULL AND status = 'COMPLETED'");
    }

    public function down(): void
    {
        DB::statement('LOCK TABLE public.transactions, public.recurring_occurrences, public.recurring_schedule_pauses IN ACCESS EXCLUSIVE MODE');
        if (DB::table('recurring_occurrences')->exists() || DB::table('recurring_schedule_pauses')->exists()) {
            throw new RuntimeException('Rollback blocked: recurring schedule history exists. Export and resolve it explicitly first.');
        }

        DB::statement('DROP INDEX public.transactions_one_completed_per_occurrence');
        Schema::table('transactions', function (Blueprint $table): void {
            $table->dropForeign(['recurring_occurrence_id']);
            $table->dropColumn('recurring_occurrence_id');
        });
        Schema::drop('recurring_schedule_pauses');
        Schema::drop('recurring_occurrences');
        Schema::table('recurring_schedules', function (Blueprint $table): void {
            $table->dropColumn('revision');
        });
    }
};
