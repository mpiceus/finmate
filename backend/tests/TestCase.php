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
        if ($connection !== 'pgsql'
            || ($database['host'] ?? null) !== '127.0.0.1'
            || (string) ($database['port'] ?? '') !== '55432'
            || ! str_starts_with((string) ($database['database'] ?? ''), 'finmate_auth_test')) {
            throw new \RuntimeException('Feature tests refuse to run outside the isolated local PostgreSQL test database.');
        }
    }
}
