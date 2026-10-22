<?php

use App\Support\SchemaSnapshot;
use Illuminate\Contracts\Console\Kernel;

require __DIR__.'/../vendor/autoload.php';
$app = require __DIR__.'/../bootstrap/app.php';
$app->make(Kernel::class)->bootstrap();

$connection = $app->make('db')->connection('pgsql');
$pdo = $connection->getPdo();
$backupRoot = 'D:/finmate/.migration-test/backups';
$timestamp = gmdate('Ymd\THis\Z');
$sqlPath = $backupRoot.'/finmate-neon-pre-phase1-'.$timestamp.'.sql';
$manifestPath = $backupRoot.'/finmate-neon-pre-phase1-'.$timestamp.'.json';
$tables = ['users', 'accounts', 'categories', 'budgets', 'saving_goals', 'goal_contributions', 'recurring_schedules', 'transactions'];
$identities = [
    'users' => ['user_id', 'users_user_id_seq'],
    'accounts' => ['account_id', 'accounts_account_id_seq'],
    'categories' => ['category_id', 'categories_category_id_seq'],
    'budgets' => ['budget_id', 'budgets_budget_id_seq'],
    'saving_goals' => ['goal_id', 'saving_goals_goal_id_seq'],
    'goal_contributions' => ['contribution_id', 'goal_contributions_contribution_id_seq'],
    'recurring_schedules' => ['schedule_id', 'recurring_schedules_schedule_id_seq'],
    'transactions' => ['transaction_id', 'transactions_transaction_id_seq'],
];

if (! is_dir($backupRoot) && ! mkdir($backupRoot, 0700, true) && ! is_dir($backupRoot)) {
    throw new RuntimeException('Cannot create backup directory.');
}
$stream = fopen($sqlPath, 'wb');
if ($stream === false) {
    throw new RuntimeException('Cannot create backup file.');
}

try {
    $pdo->exec('BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ READ ONLY');
    $pdo->exec("SET LOCAL statement_timeout = '60s'");
    $snapshot = SchemaSnapshot::capture($connection);
    if (SchemaSnapshot::differences($snapshot) !== []) {
        throw new RuntimeException('Source schema differs from SQL v1; backup aborted.');
    }
    fwrite($stream, "-- FinMate pre-Phase-1 logical backup generated via a READ ONLY transaction.\n");
    fwrite($stream, "\\set ON_ERROR_STOP on\nBEGIN;\nSET LOCAL session_replication_role = replica;\n\n");
    fwrite($stream, file_get_contents(database_path('baseline/source-v1.sql'))."\n");
    $counts = [];
    foreach ($tables as $table) {
        $columns = $pdo->query("SELECT column_name FROM information_schema.columns WHERE table_schema = 'public' AND table_name = ".$pdo->quote($table).' ORDER BY ordinal_position')->fetchAll(PDO::FETCH_COLUMN);
        $quotedColumns = implode(', ', array_map(static fn (string $column): string => '"'.str_replace('"', '""', $column).'"', $columns));
        $statement = $pdo->query('SELECT * FROM public."'.$table.'" ORDER BY "'.$identities[$table][0].'"');
        $counts[$table] = 0;
        while ($row = $statement->fetch(PDO::FETCH_ASSOC)) {
            $values = array_map(static fn ($value): string => $value === null ? 'NULL' : $pdo->quote((string) $value), array_values($row));
            fwrite($stream, 'INSERT INTO public."'.$table.'" ('.$quotedColumns.') OVERRIDING SYSTEM VALUE VALUES ('.implode(', ', $values).');'."\n");
            $counts[$table]++;
        }
        fwrite($stream, "\n");
    }
    foreach ($identities as [$column, $sequence]) {
        $state = $pdo->query('SELECT last_value, is_called FROM public."'.$sequence.'"')->fetch(PDO::FETCH_ASSOC);
        fwrite($stream, "SELECT pg_catalog.setval('public.\"{$sequence}\"', {$state['last_value']}, ".($state['is_called'] ? 'true' : 'false').");\n");
    }
    fwrite($stream, "\nSET LOCAL session_replication_role = origin;\nCOMMIT;\n");
    $neon = collect($pdo->query("SELECT name, setting FROM pg_settings WHERE name IN ('neon.project_id', 'neon.branch_id', 'neon.endpoint_id')")->fetchAll(PDO::FETCH_OBJ))->pluck('setting', 'name')->all();
    $pdo->rollBack();
    fclose($stream);

    $manifest = [
        'created_at_utc' => gmdate('c'),
        'backup_kind' => 'PDO logical SQL, REPEATABLE READ READ ONLY',
        'sql_path' => $sqlPath,
        'sql_sha256' => hash_file('sha256', $sqlPath),
        'sql_bytes' => filesize($sqlPath),
        'source' => [
            'project_id' => $neon['neon.project_id'] ?? null,
            'branch_id' => $neon['neon.branch_id'] ?? null,
            'endpoint_id' => $neon['neon.endpoint_id'] ?? null,
            'database' => $connection->getDatabaseName(),
        ],
        'source_row_counts' => $counts,
        'schema_matches_v1' => true,
        'restore_test' => 'pending',
    ];
    file_put_contents($manifestPath, json_encode($manifest, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR).PHP_EOL);
    echo json_encode(['sql_path' => $sqlPath, 'manifest_path' => $manifestPath, 'sql_sha256' => $manifest['sql_sha256'], 'sql_bytes' => $manifest['sql_bytes'], 'row_counts' => $counts], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR).PHP_EOL;
} catch (Throwable $exception) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    if (is_resource($stream)) {
        fclose($stream);
    }
    fwrite(STDERR, 'Backup failed: '.get_class($exception).': '.$exception->getMessage().PHP_EOL);
    exit(1);
}
