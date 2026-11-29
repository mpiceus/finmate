<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::statement('LOCK TABLE public.accounts IN SHARE MODE');
        if (DB::table('accounts')->select('user_id')->where('account_type', 'CASH')->groupBy('user_id')->havingRaw('COUNT(*) > 1')->exists()) {
            throw new RuntimeException('Migration blocked: duplicate CASH accounts exist. No records were changed.');
        }
        DB::statement("CREATE UNIQUE INDEX accounts_one_cash_per_user ON public.accounts (user_id) WHERE account_type = 'CASH'");
    }

    public function down(): void
    {
        DB::statement('DROP INDEX public.accounts_one_cash_per_user');
    }
};
