<?php

use App\Console\Commands\AdoptBaseline;
use App\Support\SchemaSnapshot;
use Illuminate\Contracts\Console\Kernel;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\DB;

// This runner cannot select Neon: connection, host, port, role and database prefix are fixed.
require __DIR__.'/../vendor/autoload.php';
$app = require __DIR__.'/../bootstrap/app.php';
$app->make(Kernel::class)->bootstrap();

$prefix = 'finmate_migration_test_'.gmdate('YmdHis').'_'.bin2hex(random_bytes(3));
$admin = new PDO('pgsql:host=127.0.0.1;port=55432;dbname=postgres;sslmode=disable;connect_timeout=5', 'finmate_test', '', [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
$databases = [];
$checks = [];
$baselinePath = 'database/migrations/2026_10_22_000000_create_finmate_v1_baseline.php';
$phasePath = 'database/migrations';

function check(bool $condition, string $label): void
{
    global $checks;
    if (! $condition) {
        throw new RuntimeException('FAIL: '.$label);
    }
    $checks[] = $label;
    echo 'PASS: '.$label.PHP_EOL;
}

function database(string $label): void
{
    global $prefix, $admin, $databases;
    $name = $prefix.'_'.$label;
    if (! preg_match('/^finmate_migration_test_[a-z0-9_]+$/', $name) || strlen($name) > 63) {
        throw new RuntimeException('Unsafe test database name.');
    }
    $admin->exec('CREATE DATABASE "'.$name.'"');
    $databases[] = $name;
    DB::purge('migration_test');
    config(['database.default' => 'migration_test', 'database.connections.migration_test' => [
        'driver' => 'pgsql', 'url' => null, 'host' => '127.0.0.1', 'port' => '55432',
        'database' => $name, 'username' => 'finmate_test', 'password' => '',
        'charset' => 'utf8', 'prefix' => '', 'search_path' => 'public', 'sslmode' => 'disable',
    ]]);
    app('migration.repository')->setSource('migration_test');
    app('migrator')->setConnection('migration_test');
}

function snapshot(): array
{
    return DB::transaction(fn () => SchemaSnapshot::capture(DB::connection()));
}

function command(string $name, array $options = [], bool $success = true, ?string $failureContains = null): void
{
    try {
        $status = Artisan::call($name, $options);
    } catch (Throwable $error) {
        if ($success || ($failureContains !== null && ! str_contains($error->getMessage(), $failureContains))) {
            throw $error;
        }

        return;
    }
    if (($status === 0) !== $success) {
        throw new RuntimeException($name.' unexpected status '.$status.': '.Artisan::output());
    }
    if (! $success && $failureContains !== null && ! str_contains(Artisan::output(), $failureContains)) {
        throw new RuntimeException($name.' failed for an unexpected reason: '.Artisan::output());
    }
}

function rejectSql(string $sql, string $state, string $label): void
{
    DB::beginTransaction();
    try {
        DB::statement($sql);
    } catch (Throwable $error) {
        DB::rollBack();
        check((string) $error->getCode() === $state, $label);

        return;
    }
    DB::rollBack();
    throw new RuntimeException('Expected rejection: '.$label);
}

function fixture(): void
{
    DB::statement("INSERT INTO users (full_name, email, password_hash) VALUES ('Migration fixture', 'fixture@example.test', 'test-hash'), ('Other fixture', 'other@example.test', 'other-hash')");
    DB::statement("INSERT INTO accounts (user_id, account_name, account_type, initial_balance) VALUES (1, 'Cash', 'CASH', 123.45), (2, 'Cash', 'CASH', 50)");
    DB::statement("INSERT INTO categories (user_id, category_name, category_type, need_type) VALUES (1, 'Food', 'EXPENSE', 'ESSENTIAL')");
}

try {
    database('source');
    DB::unprepared(file_get_contents(database_path('baseline/source-v1.sql')));
    DB::statement('SET search_path = public');
    $expected = snapshot();
    file_put_contents(database_path('baseline/expected-v1.json'), json_encode(SchemaSnapshot::comparable($expected), JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR).PHP_EOL);
    check(count($expected['tables']) === 8 && count($expected['columns']) === 68, 'SQL v1 imports independently with 8 tables / 68 columns');
    $neon = json_decode(file_get_contents(base_path('docs/migrations/neon-schema-before.json')), true, flags: JSON_THROW_ON_ERROR);
    check(SchemaSnapshot::differences($neon) === [], 'Neon snapshot exactly matches independently imported SQL v1 metadata');

    database('fresh');
    command('migrate', ['--path' => $baselinePath, '--force' => true]);
    check(SchemaSnapshot::differences(snapshot()) === [], 'Baseline on empty PostgreSQL reproduces SQL v1');
    fixture();
    $beforeRows = DB::table('users')->orderBy('user_id')->get()->toJson();
    command('migrate', ['--path' => $phasePath, '--force' => true]);
    check(DB::table('migrations')->where('batch', 1)->count() === 1 && DB::table('migrations')->where('batch', 2)->count() === 4, 'Baseline and four additions are separate batches');
    check(DB::table('users')->orderBy('user_id')->get(['user_id', 'full_name', 'email', 'password_hash', 'created_at', 'updated_at'])->toJson() === $beforeRows, 'Existing user data preserved by additions');
    rejectSql("INSERT INTO accounts (user_id, account_name, account_type) VALUES (1, 'Duplicate', 'CASH')", '23505', 'Partial unique index rejects second CASH for same user');
    DB::statement("INSERT INTO accounts (user_id, account_name, account_type) VALUES (1, 'Bank A', 'REGULAR'), (1, 'Bank B', 'REGULAR')");
    check(DB::table('accounts')->where('account_type', 'REGULAR')->count() === 2, 'Partial index allows multiple non-CASH accounts');
    rejectSql("INSERT INTO users (user_id, full_name, email, password_hash) VALUES (99, 'Explicit ID', 'explicit@example.test', 'hash')", '428C9', 'Baseline preserves GENERATED ALWAYS identity');
    rejectSql("INSERT INTO accounts (user_id, account_name, account_type, initial_balance) VALUES (1, 'Invalid', 'REGULAR', -1)", '23514', 'Baseline CHECK rejects negative initial balance');
    rejectSql("INSERT INTO accounts (user_id, account_name, account_type) VALUES (999, 'Orphan', 'REGULAR')", '23503', 'Baseline foreign keys reject orphan accounts');
    DB::statement("UPDATE categories SET need_type = 'REQUIRED' WHERE category_id = 1");
    check(DB::table('categories')->where('need_type', 'REQUIRED')->exists(), 'Expanded CHECK accepts REQUIRED');
    rejectSql("UPDATE categories SET need_type = 'INVALID'", '23514', 'Expanded CHECK rejects unknown need type');
    DB::statement("UPDATE categories SET need_type = 'ESSENTIAL' WHERE category_id = 1");
    DB::statement("INSERT INTO users (full_name, email, password_hash, google_id) VALUES ('Google fixture', 'google@example.test', NULL, 'google-sub-1')");
    rejectSql("UPDATE users SET google_id = 'google-sub-1' WHERE user_id = 1", '23505', 'Google subject is unique');
    DB::statement("UPDATE users SET password_hash = 'resolved-test-hash', google_id = NULL WHERE email = 'google@example.test'");
    DB::statement("INSERT INTO personal_access_tokens (tokenable_type, tokenable_id, name, token, abilities, expires_at) VALUES ('App\\Models\\User', 1, 'fixture', repeat('a', 64), '[\"*\"]', CURRENT_TIMESTAMP + INTERVAL '1 day')");
    rejectSql("INSERT INTO personal_access_tokens (tokenable_type, tokenable_id, name, token) VALUES ('App\\Models\\User', 2, 'duplicate', repeat('a', 64))", '23505', 'Sanctum token hashes are unique');
    command('migrate:rollback', ['--path' => $phasePath, '--step' => 1, '--force' => true], false, 'personal access tokens exist');
    check(DB::getSchemaBuilder()->hasTable('personal_access_tokens') && DB::table('personal_access_tokens')->count() === 1, 'Rollback refuses to silently delete active token data');
    DB::table('personal_access_tokens')->delete();
    command('migrate:rollback', ['--path' => $phasePath, '--batch' => 2, '--force' => true]);
    check(SchemaSnapshot::differences(snapshot()) === [], 'Rollback all additions restores exact SQL v1 schema');
    check(DB::table('accounts')->where('account_id', 1)->value('initial_balance') === '123.45', 'Rollback preserves business data and numeric precision');
    command('migrate:rollback', ['--path' => $phasePath, '--force' => true], false, 'baseline is permanent');
    check(DB::getSchemaBuilder()->hasTable('users') && DB::table('migrations')->where('migration', AdoptBaseline::BASELINE)->exists(), 'Baseline rollback is blocked and tables/history survive');
    command('migrate', ['--path' => $phasePath, '--force' => true]);
    check(DB::getSchemaBuilder()->hasColumn('users', 'google_id'), 'Additions can be reapplied after rollback');

    database('adopt');
    DB::unprepared(file_get_contents(database_path('baseline/source-v1.sql')));
    DB::statement('SET search_path = public');
    fixture();
    $before = snapshot();
    command('finmate:migration-check');
    command('finmate:baseline');
    check(! DB::getSchemaBuilder()->hasTable('migrations'), 'Adoption preview creates no migration repository');
    command('finmate:baseline', ['--apply' => true]);
    command('finmate:baseline', ['--apply' => true]);
    check(DB::table('migrations')->count() === 1, 'Adoption is idempotent with a single batch-1 record');
    check(SchemaSnapshot::comparable(snapshot()) === SchemaSnapshot::comparable($before), 'Adoption changes no business schema');
    check(DB::table('users')->count() === 2 && DB::table('accounts')->count() === 2, 'Adoption preserves preexisting data');
    command('migrate', ['--path' => $phasePath, '--force' => true]);
    check(DB::table('migrations')->where('batch', 2)->count() === 4, 'Adopted baseline is skipped and additions run in batch 2');
    command('finmate:migration-check', ['--rollback' => true]);
    command('migrate:rollback', ['--path' => $phasePath, '--batch' => 2, '--force' => true]);
    check(SchemaSnapshot::differences(snapshot()) === [], 'Adopted database returns to v1 after rollback additions');
    DB::statement('ALTER TABLE public.accounts ALTER COLUMN account_name TYPE varchar(101)');
    command('finmate:baseline', ['--apply' => true], false, 'Schema drift detected: columns');
    check(DB::table('migrations')->count() === 1, 'Column drift refuses adoption without changing history');

    database('duplicates');
    DB::unprepared(file_get_contents(database_path('baseline/source-v1.sql')));
    DB::statement('SET search_path = public');
    fixture();
    DB::statement("INSERT INTO accounts (user_id, account_name, account_type) VALUES (1, 'Duplicate existing', 'CASH')");
    command('finmate:migration-check', [], false, 'Data blockers found');
    check(! DB::getSchemaBuilder()->hasTable('migrations'), 'Duplicate CASH preflight is read-only before adoption');
    command('finmate:baseline', ['--apply' => true]);
    command('migrate', ['--path' => $phasePath, '--force' => true], false, 'duplicate CASH accounts exist');
    check(! DB::table('migrations')->where('migration', '2026_10_22_000300_enforce_one_cash_account_per_user')->exists(), 'Duplicate CASH blocks index migration without recording it');
    check(DB::table('accounts')->count() === 3, 'Duplicate CASH rejection changes no account rows');
    command('migrate:rollback', ['--path' => $phasePath, '--batch' => 2, '--force' => true]);
    check(SchemaSnapshot::differences(snapshot()) === [], 'Partial failed rollout can roll back completed additions');

    database('dirty');
    command('migrate', ['--path' => $baselinePath, '--force' => true]);
    command('migrate', ['--path' => $phasePath, '--force' => true]);
    fixture();
    DB::statement("UPDATE categories SET need_type = 'REQUIRED'");
    command('finmate:migration-check', ['--rollback' => true], false, 'Data blockers found');
    check(DB::table('migrations')->count() === 5, 'Rollback preflight catches data blockers before any migration is undone');
    command('migrate:rollback', ['--path' => 'database/migrations/2026_10_22_000200_expand_category_need_type.php', '--batch' => 2, '--force' => true], false, 'REQUIRED categories exist');
    check(DB::table('categories')->value('need_type') === 'REQUIRED', 'REQUIRED category blocks rollback without remapping data');
    DB::statement("UPDATE users SET password_hash = NULL, google_id = 'subject' WHERE user_id = 1");
    command('migrate:rollback', ['--path' => 'database/migrations/2026_10_22_000100_add_google_identity_to_users.php', '--batch' => 2, '--force' => true], false, 'NULL password_hash exist');
    check(DB::getSchemaBuilder()->hasColumn('users', 'google_id') && DB::table('users')->whereNull('password_hash')->count() === 1, 'NULL password blocks rollback atomically');
    DB::statement("UPDATE users SET password_hash = 'resolved-hash' WHERE user_id = 1");
    command('migrate:rollback', ['--path' => 'database/migrations/2026_10_22_000100_add_google_identity_to_users.php', '--batch' => 2, '--force' => true], false, 'linked Google identities exist');
    check(DB::table('users')->where('user_id', 1)->value('google_id') === 'subject', 'Linked Google identity blocks destructive rollback');

    database('drift');
    DB::unprepared(file_get_contents(database_path('baseline/source-v1.sql')));
    DB::statement('SET search_path = public');
    DB::statement('ALTER TABLE public.categories DROP CONSTRAINT categories_need_type_check');
    command('finmate:baseline', ['--apply' => true], false, 'Schema drift detected: constraints');
    check(! DB::getSchemaBuilder()->hasTable('migrations'), 'Missing CHECK refuses adoption before repository creation');

    database('history');
    DB::unprepared(file_get_contents(database_path('baseline/source-v1.sql')));
    DB::statement('SET search_path = public');
    app('migration.repository')->createRepository();
    app('migration.repository')->log('unexpected_manual_entry', 1);
    command('finmate:baseline', ['--apply' => true], false, 'Unexpected migration history');
    check(DB::table('migrations')->count() === 1 && DB::table('migrations')->value('migration') === 'unexpected_manual_entry', 'Unexpected migration history refuses adoption unchanged');

    database('all_at_once');
    command('migrate', ['--path' => $phasePath, '--force' => true]);
    check(DB::table('migrations')->count() === 5 && DB::getSchemaBuilder()->hasTable('personal_access_tokens'), 'Default migrate builds all baseline and Phase 1 objects on empty PostgreSQL');

    file_put_contents(base_path('docs/migrations/test-results.json'), json_encode([
        'tested_at_utc' => gmdate('c'), 'postgresql' => $admin->query('SELECT version()')->fetchColumn(),
        'target' => '127.0.0.1:55432 only', 'databases' => $databases,
        'passed' => count($checks), 'checks' => $checks,
    ], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR).PHP_EOL);
    echo count($checks).' checks passed. Test databases retained in the isolated local cluster.'.PHP_EOL;
} catch (Throwable $error) {
    fwrite(STDERR, get_class($error).': '.$error->getMessage().PHP_EOL.$error->getTraceAsString().PHP_EOL);
    exit(1);
}
