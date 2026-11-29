<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('budget_goal_allocation_snapshots', function (Blueprint $table): void {
            $table->unsignedBigInteger('budget_id')->primary();
            $table->decimal('total_goal_allocation', 15, 2)->default(0);
            $table->jsonb('goal_allocations')->default(DB::raw("'[]'::jsonb"));
            $table->timestamp('calculated_at');
            $table->timestamp('finalized_at')->nullable();
            $table->foreign('budget_id')->references('budget_id')->on('budgets');
        });
        DB::statement('ALTER TABLE public.budget_goal_allocation_snapshots ADD CONSTRAINT budget_goal_allocation_nonnegative CHECK (total_goal_allocation >= 0)');
    }

    public function down(): void
    {
        if (DB::table('budget_goal_allocation_snapshots')->whereNotNull('finalized_at')->exists()) {
            throw new RuntimeException('Rollback blocked: finalized Budget-Goal history exists.');
        }
        Schema::drop('budget_goal_allocation_snapshots');
    }
};
