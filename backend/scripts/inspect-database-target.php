<?php

use Illuminate\Contracts\Console\Kernel;

require __DIR__.'/../vendor/autoload.php';
$app = require __DIR__.'/../bootstrap/app.php';
$app->make(Kernel::class)->bootstrap();

try {
    $connection = $app->make('db')->connection();
    if ($connection->getDriverName() !== 'pgsql') {
        throw new RuntimeException('PostgreSQL is required.');
    }

    $pdo = $connection->getPdo();
    $pdo->exec('BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ READ ONLY');
    $pdo->exec("SET LOCAL statement_timeout = '15s'");
    $identity = $pdo->query(<<<'SQL'
        SELECT current_database() AS database_name,
               current_user AS database_role,
               current_schema() AS schema_name,
               version() AS server_version,
               current_setting('transaction_read_only') AS transaction_read_only,
               pg_is_in_recovery() AS is_replica,
               inet_server_port() AS server_port
        SQL)->fetch(PDO::FETCH_ASSOC);
    $neonSettings = $pdo->query(<<<'SQL'
        SELECT name, setting
        FROM pg_settings
        WHERE name IN ('neon.project_id', 'neon.branch_id', 'neon.endpoint_id', 'neon.compute_mode')
        ORDER BY name
        SQL)->fetchAll(PDO::FETCH_ASSOC);
    $pdo->rollBack();

    $configuredHost = (string) config('database.connections.pgsql.host');
    $hostParts = explode('.', $configuredHost);
    $endpointLabel = $hostParts[0] ?? '';
    $safe = [
        'app_environment' => $app->environment(),
        'connection_name' => $connection->getName(),
        'database_name' => $identity['database_name'],
        'database_role' => $identity['database_role'],
        'schema_name' => $identity['schema_name'],
        'server_version' => $identity['server_version'],
        'server_port' => $identity['server_port'],
        'transaction_read_only' => $identity['transaction_read_only'],
        'is_replica' => $identity['is_replica'],
        'host_is_neon' => str_ends_with($configuredHost, '.neon.tech'),
        'endpoint_label_sha256' => hash('sha256', $endpointLabel),
        'endpoint_label_mentions_development' => str_contains(strtolower($endpointLabel), 'dev'),
        'neon_settings' => $neonSettings,
    ];

    echo json_encode($safe, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR).PHP_EOL;
} catch (Throwable $exception) {
    if (isset($pdo) && $pdo->inTransaction()) {
        $pdo->rollBack();
    }
    fwrite(STDERR, 'Read-only target inspection failed: '.get_class($exception).PHP_EOL);
    exit(1);
}
