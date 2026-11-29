<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::statement('ALTER TABLE public.users ADD COLUMN google_id varchar(255) NULL, ALTER COLUMN password_hash DROP NOT NULL, ADD CONSTRAINT users_google_id_unique UNIQUE (google_id)');
    }

    public function down(): void
    {
        DB::statement('LOCK TABLE public.users IN ACCESS EXCLUSIVE MODE');
        if (DB::table('users')->whereNull('password_hash')->exists()) {
            throw new RuntimeException('Rollback blocked: users with NULL password_hash exist. Resolve authentication explicitly first.');
        }
        if (DB::table('users')->whereNotNull('google_id')->exists()) {
            throw new RuntimeException('Rollback blocked: linked Google identities exist. Export and resolve them explicitly first.');
        }
        DB::statement('ALTER TABLE public.users DROP CONSTRAINT users_google_id_unique, DROP COLUMN google_id, ALTER COLUMN password_hash SET NOT NULL');
    }
};
