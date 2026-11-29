<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('goal_contributions', function (Blueprint $table): void {
            $table->string('entry_type', 20)->default('CONTRIBUTION');
            $table->unsignedBigInteger('source_contribution_id')->nullable();
            $table->foreign('source_contribution_id')->references('contribution_id')->on('goal_contributions');
            $table->index(['goal_id', 'account_id', 'entry_type'], 'goal_contributions_reservation_index');
        });
        DB::statement("ALTER TABLE public.goal_contributions ADD CONSTRAINT goal_contributions_entry_type_check CHECK (entry_type IN ('CONTRIBUTION', 'RELEASE'))");
        DB::statement("ALTER TABLE public.goal_contributions ADD CONSTRAINT goal_contributions_source_check CHECK ((entry_type = 'CONTRIBUTION' AND source_contribution_id IS NULL) OR (entry_type = 'RELEASE' AND source_contribution_id IS NOT NULL))");

        Schema::table('transactions', function (Blueprint $table): void {
            $table->unsignedBigInteger('saving_goal_id')->nullable();
            $table->foreign('saving_goal_id')->references('goal_id')->on('saving_goals');
            $table->index(['saving_goal_id', 'status'], 'transactions_saving_goal_status_index');
        });
    }

    public function down(): void
    {
        DB::statement('LOCK TABLE public.transactions, public.goal_contributions IN ACCESS EXCLUSIVE MODE');
        if (DB::table('transactions')->whereNotNull('saving_goal_id')->exists()
            || DB::table('goal_contributions')->where('entry_type', 'RELEASE')->exists()) {
            throw new RuntimeException('Rollback blocked: Saving Goal audit history exists.');
        }
        Schema::table('transactions', function (Blueprint $table): void {
            $table->dropIndex('transactions_saving_goal_status_index');
            $table->dropForeign(['saving_goal_id']);
            $table->dropColumn('saving_goal_id');
        });
        Schema::table('goal_contributions', function (Blueprint $table): void {
            $table->dropIndex('goal_contributions_reservation_index');
            $table->dropForeign(['source_contribution_id']);
            $table->dropColumn(['entry_type', 'source_contribution_id']);
        });
    }
};
