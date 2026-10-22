<?php

use Illuminate\Contracts\Console\Kernel;

// Read metadata only. Never install the migration repository or execute DDL.
require __DIR__.'/../vendor/autoload.php';
$app = require __DIR__.'/../bootstrap/app.php';
$app->make(Kernel::class)->bootstrap();

try {
    $connection = $app->make('db')->connection();
    if ($connection->getDriverName() !== 'pgsql') {
        throw new RuntimeException('Inspection requires PostgreSQL.');
    }
    $pdo = $connection->getPdo();
    $pdo->exec('BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ READ ONLY');
    $pdo->exec("SET LOCAL statement_timeout = '15s'");
    $queries = require __DIR__.'/../database/baseline/catalog-queries.php';
    $result = ['captured_at_utc' => gmdate('c')];
    foreach ($queries as $name => $sql) {
        $result[$name] = $pdo->query($sql)->fetchAll(PDO::FETCH_ASSOC);
    }
    $repository = $pdo->query("SELECT to_regclass('public.migrations') IS NOT NULL")->fetchColumn();
    $result['migration_history'] = $repository
        ? $pdo->query('SELECT migration, batch FROM public.migrations ORDER BY id')->fetchAll(PDO::FETCH_ASSOC)
        : null;
    $pdo->rollBack();
    echo json_encode($result, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR).PHP_EOL;
} catch (Throwable $exception) {
    if (isset($pdo) && $pdo->inTransaction()) {
        $pdo->rollBack();
    }
    // Connection exceptions may contain credentials; deliberately omit messages.
    fwrite(STDERR, 'Read-only inspection failed: '.get_class($exception).' (code '.$exception->getCode().').'.PHP_EOL);
    exit(1);
}
