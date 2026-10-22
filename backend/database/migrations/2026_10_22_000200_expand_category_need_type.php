<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::statement("ALTER TABLE public.categories DROP CONSTRAINT categories_need_type_check, ADD CONSTRAINT categories_need_type_check CHECK (need_type IN ('REQUIRED', 'ESSENTIAL', 'WANT'))");
    }

    public function down(): void
    {
        DB::statement('LOCK TABLE public.categories IN ACCESS EXCLUSIVE MODE');
        if (DB::table('categories')->where('need_type', 'REQUIRED')->exists()) {
            throw new RuntimeException('Rollback blocked: REQUIRED categories exist. Resolve their classification explicitly first.');
        }
        DB::statement("ALTER TABLE public.categories DROP CONSTRAINT categories_need_type_check, ADD CONSTRAINT categories_need_type_check CHECK (((need_type)::text = ANY ((ARRAY['ESSENTIAL'::character varying, 'WANT'::character varying])::text[])))");
    }
};
