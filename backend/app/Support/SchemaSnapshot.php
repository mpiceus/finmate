<?php

namespace App\Support;

use Illuminate\Database\Connection;
use RuntimeException;

final class SchemaSnapshot
{
    public static function capture(Connection $connection): array
    {
        if ($connection->getDriverName() !== 'pgsql') {
            throw new RuntimeException('PostgreSQL is required.');
        }
        $connection->statement('SET LOCAL search_path = public');
        $result = [];
        foreach (require database_path('baseline/catalog-queries.php') as $name => $query) {
            $result[$name] = $connection->getPdo()->query($query)->fetchAll(\PDO::FETCH_ASSOC);
        }

        return $result;
    }

    public static function comparable(array $snapshot): array
    {
        unset($snapshot['server'], $snapshot['captured_at_utc'], $snapshot['migration_history']);
        foreach ($snapshot as $key => &$rows) {
            $rows = array_values(array_filter($rows, static function (array $row) use ($key): bool {
                $table = $row['table_name'] ?? $row['tablename'] ?? null;

                return $table !== 'migrations'
                    && ! ($key === 'sequences' && $row['sequencename'] === 'migrations_id_seq');
            }));
        }
        unset($rows);

        return $snapshot;
    }

    public static function differences(array $actual): array
    {
        $expected = json_decode(file_get_contents(database_path('baseline/expected-v1.json')), true, flags: JSON_THROW_ON_ERROR);
        $actual = self::comparable($actual);
        $expected = self::comparable($expected);

        return array_keys(array_filter($expected, static fn ($rows, $key) => $rows !== ($actual[$key] ?? null), ARRAY_FILTER_USE_BOTH));
    }
}
