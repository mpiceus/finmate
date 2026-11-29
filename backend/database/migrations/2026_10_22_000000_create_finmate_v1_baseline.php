<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        if (DB::connection()->getDriverName() !== 'pgsql') {
            throw new RuntimeException('FinMate baseline requires PostgreSQL.');
        }
        // Exact schema-only DDL from SQL v1, including ALWAYS identities and named constraints.
        // Existing databases must use finmate:baseline, never skip individual tables.
        DB::unprepared(file_get_contents(database_path('baseline/v1.sql')));
    }

    public function down(): void
    {
        throw new RuntimeException('FinMate v1 baseline is permanent. Only roll back Phase 1 additions.');
    }
};
