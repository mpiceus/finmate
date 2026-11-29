<?php

use Illuminate\Contracts\Console\Kernel;

require __DIR__.'/../vendor/autoload.php';
$app = require __DIR__.'/../bootstrap/app.php';
$app->make(Kernel::class)->bootstrap();

$connection = $app->make('db')->connection('pgsql');
$pdo = $connection->getPdo();
$expectedMigrations = [
    '2026_10_22_000000_create_finmate_v1_baseline' => 1,
    '2026_10_22_000100_add_google_identity_to_users' => 2,
    '2026_10_22_000200_expand_category_need_type' => 2,
    '2026_10_22_000300_enforce_one_cash_account_per_user' => 2,
    '2026_10_22_000400_create_personal_access_tokens_table' => 2,
];
$businessTables = ['accounts', 'budgets', 'categories', 'goal_contributions', 'recurring_schedules', 'saving_goals', 'transactions', 'users'];

try {
    $pdo->exec('BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ READ ONLY');
    $pdo->exec("SET LOCAL statement_timeout = '30s'");

    $migrationRows = $pdo->query('SELECT migration, batch FROM public.migrations ORDER BY id')->fetchAll(PDO::FETCH_KEY_PAIR);
    if (array_map('intval', $migrationRows) !== $expectedMigrations) {
        throw new RuntimeException('Migration history does not match expected batches.');
    }

    $columns = $pdo->query("SELECT table_name, column_name, data_type, character_maximum_length, is_nullable FROM information_schema.columns WHERE table_schema = 'public' ORDER BY table_name, ordinal_position")->fetchAll(PDO::FETCH_ASSOC);
    $userColumns = array_values(array_filter($columns, static fn (array $column): bool => $column['table_name'] === 'users'));
    $google = array_values(array_filter($userColumns, static fn (array $column): bool => $column['column_name'] === 'google_id'));
    $password = array_values(array_filter($userColumns, static fn (array $column): bool => $column['column_name'] === 'password_hash'));
    if (count($userColumns) !== 7 || count($google) !== 1 || $google[0]['data_type'] !== 'character varying' || (int) $google[0]['character_maximum_length'] !== 255 || $google[0]['is_nullable'] !== 'YES' || $password[0]['is_nullable'] !== 'YES') {
        throw new RuntimeException('Users Phase 1 columns do not match expected schema.');
    }

    $tokenColumns = array_values(array_filter($columns, static fn (array $column): bool => $column['table_name'] === 'personal_access_tokens'));
    if (array_column($tokenColumns, 'column_name') !== ['id', 'tokenable_type', 'tokenable_id', 'name', 'token', 'abilities', 'last_used_at', 'expires_at', 'created_at', 'updated_at']) {
        throw new RuntimeException('Personal access token columns do not match expected schema.');
    }

    $constraints = $pdo->query("SELECT c.relname AS table_name, con.conname, con.contype, pg_get_constraintdef(con.oid, true) AS definition FROM pg_constraint con JOIN pg_class c ON c.oid = con.conrelid JOIN pg_namespace n ON n.oid = c.relnamespace WHERE n.nspname = 'public' ORDER BY c.relname, con.conname")->fetchAll(PDO::FETCH_ASSOC);
    $constraintMap = collect($constraints)->keyBy('conname');
    foreach (['users_google_id_unique', 'categories_need_type_check', 'personal_access_tokens_pkey', 'personal_access_tokens_token_unique'] as $name) {
        if (! $constraintMap->has($name)) {
            throw new RuntimeException('Missing constraint: '.$name);
        }
    }
    $needType = $constraintMap->get('categories_need_type_check')['definition'];
    foreach (['REQUIRED', 'ESSENTIAL', 'WANT'] as $value) {
        if (! str_contains($needType, $value)) {
            throw new RuntimeException('Category CHECK is missing '.$value.'.');
        }
    }

    $indexes = $pdo->query("SELECT indexname, indexdef FROM pg_indexes WHERE schemaname = 'public' ORDER BY indexname")->fetchAll(PDO::FETCH_KEY_PAIR);
    if (! isset($indexes['accounts_one_cash_per_user']) || ! str_contains($indexes['accounts_one_cash_per_user'], "WHERE ((account_type)::text = 'CASH'::text)")) {
        throw new RuntimeException('CASH partial unique index is missing or incorrect.');
    }
    foreach (['personal_access_tokens_tokenable_type_tokenable_id_index', 'personal_access_tokens_expires_at_index'] as $name) {
        if (! isset($indexes[$name])) {
            throw new RuntimeException('Missing Sanctum index: '.$name);
        }
    }

    $rowCounts = [];
    foreach ($businessTables as $table) {
        $rowCounts[$table] = (int) $pdo->query('SELECT count(*) FROM public."'.$table.'"')->fetchColumn();
    }
    $tokenCount = (int) $pdo->query('SELECT count(*) FROM public.personal_access_tokens')->fetchColumn();
    $duplicateCash = (int) $pdo->query("SELECT count(*) FROM (SELECT user_id FROM public.accounts WHERE account_type = 'CASH' GROUP BY user_id HAVING count(*) > 1) duplicates")->fetchColumn();
    $pdo->rollBack();

    echo json_encode([
        'verified_at_utc' => gmdate('c'),
        'transaction' => 'REPEATABLE READ READ ONLY',
        'migration_history' => $expectedMigrations,
        'public_tables' => count(array_unique(array_column($columns, 'table_name'))),
        'users_columns' => count($userColumns),
        'personal_access_tokens_columns' => count($tokenColumns),
        'google_id_unique' => true,
        'password_hash_nullable' => true,
        'need_type_values' => ['REQUIRED', 'ESSENTIAL', 'WANT', null],
        'one_cash_partial_unique_index' => true,
        'business_row_counts' => $rowCounts,
        'personal_access_tokens_rows' => $tokenCount,
        'users_with_duplicate_cash' => $duplicateCash,
    ], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR).PHP_EOL;
} catch (Throwable $exception) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    fwrite(STDERR, 'Post-migration verification failed: '.$exception->getMessage().PHP_EOL);
    exit(1);
}
