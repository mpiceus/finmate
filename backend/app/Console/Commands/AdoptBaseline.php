<?php

namespace App\Console\Commands;

use App\Support\SchemaSnapshot;
use Illuminate\Console\Command;
use Illuminate\Database\QueryException;
use Illuminate\Support\Facades\DB;
use RuntimeException;
use Throwable;

final class AdoptBaseline extends Command
{
    protected $signature = 'finmate:baseline {--apply : Create migration repository and record baseline after approval}';

    protected $description = 'Verify existing SQL v1 schema; preview baseline adoption unless --apply is explicit';

    public const BASELINE = '2026_10_22_000000_create_finmate_v1_baseline';

    public function handle(): int
    {
        $connection = DB::connection();
        if ($connection->getDriverName() !== 'pgsql') {
            $this->error('PostgreSQL is required.');

            return self::FAILURE;
        }
        try {
            $connection->beginTransaction();
            $connection->statement($this->option('apply')
                ? 'SET TRANSACTION ISOLATION LEVEL READ COMMITTED'
                : 'SET TRANSACTION ISOLATION LEVEL REPEATABLE READ READ ONLY');
            $connection->statement("SET LOCAL lock_timeout = '5s'");
            $connection->statement("SET LOCAL statement_timeout = '30s'");
            if ($this->option('apply')) {
                // Serialize adoption attempts; then freeze the schema and rows while validating.
                $connection->select('SELECT pg_advisory_xact_lock(20261022, 1)');
                $connection->statement('LOCK TABLE public.accounts, public.budgets, public.categories, public.goal_contributions, public.recurring_schedules, public.saving_goals, public.transactions, public.users IN SHARE MODE');
            }
            $differences = SchemaSnapshot::differences(SchemaSnapshot::capture($connection));
            if ($differences !== []) {
                throw new RuntimeException('Schema drift detected: '.implode(', ', $differences));
            }
            $repository = app('migration.repository');
            $repository->setSource($connection->getName());
            if ($repository->repositoryExists()) {
                $history = $connection->table('migrations')->get(['migration', 'batch']);
                if ($history->count() === 1 && $history[0]->migration === self::BASELINE && (int) $history[0]->batch === 1) {
                    $connection->rollBack();
                    $this->info('Baseline already recorded; no changes.');

                    return self::SUCCESS;
                }
                if ($history->isNotEmpty()) {
                    throw new RuntimeException('Unexpected migration history; adoption refused.');
                }
            }
            if (! $this->option('apply')) {
                $connection->rollBack();
                $this->info('SQL v1 schema matches. Preview only: would create migrations repository if absent and record baseline in batch 1. No changes.');

                return self::SUCCESS;
            }
            if (! $repository->repositoryExists()) {
                $repository->createRepository();
            }
            $repository->log(self::BASELINE, 1);
            $connection->commit();
            $this->info('Baseline recorded in batch 1. No business tables created, altered or deleted.');

            return self::SUCCESS;
        } catch (Throwable $exception) {
            if ($connection->transactionLevel() > 0) {
                $connection->rollBack();
            }
            // Do not expose connection credentials in console errors.
            $this->error($exception instanceof RuntimeException && ! $exception instanceof \PDOException && ! $exception instanceof QueryException
                ? $exception->getMessage()
                : 'Baseline operation failed; transaction rolled back ('.get_class($exception).').');

            return self::FAILURE;
        }
    }
}
