<?php

namespace Tests;

use Illuminate\Foundation\Testing\TestCase as BaseTestCase;

abstract class TestCase extends BaseTestCase
{
    protected function setUp(): void
    {
        parent::setUp();

        $connection = config('database.default');
        $database = config("database.connections.{$connection}");
        $expectedPort = getenv('GITHUB_ACTIONS') === 'true' ? (string) getenv('DB_PORT') : '55432';
        if (! ctype_digit($expectedPort) || (int) $expectedPort < 1024 || (int) $expectedPort > 65535
            || ! app()->environment('testing')
            || $connection !== 'pgsql'
            || ($database['host'] ?? null) !== '127.0.0.1'
            || (string) ($database['port'] ?? '') !== $expectedPort
            || ! str_starts_with((string) ($database['database'] ?? ''), 'finmate_auth_test')) {
            throw new \RuntimeException('Feature tests refuse to run outside the isolated local PostgreSQL test database.');
        }
    }
}
