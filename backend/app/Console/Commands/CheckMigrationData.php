<?php

namespace App\Console\Commands;

use App\Support\SchemaSnapshot;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Throwable;

final class CheckMigrationData extends Command
{
    protected $signature = 'finmate:migration-check {--rollback : Check data blockers before rolling back Phase 1}';

    protected $description = 'Read-only schema and aggregate data checks before Phase 1 migration or rollback';

    public function handle(): int
    {
        $connection = DB::connection();
        if ($connection->getDriverName() !== 'pgsql') {
            $this->error('PostgreSQL is required.');

            return self::FAILURE;
        }
        try {
            $connection->beginTransaction();
            $connection->statement('SET TRANSACTION ISOLATION LEVEL REPEATABLE READ READ ONLY');
            $connection->statement('SET LOCAL search_path = public');
            $connection->statement("SET LOCAL statement_timeout = '15s'");
            $blockers = [];
            if ($this->option('rollback')) {
                $schema = $connection->getSchemaBuilder();
                if ($schema->hasColumn('users', 'google_id')) {
                    $blockers['users_with_null_password'] = $connection->table('users')->whereNull('password_hash')->count();
                    $blockers['linked_google_identities'] = $connection->table('users')->whereNotNull('google_id')->count();
                }
                $blockers['required_categories'] = $connection->table('categories')->where('need_type', 'REQUIRED')->count();
                if ($schema->hasTable('personal_access_tokens')) {
                    $blockers['personal_access_tokens'] = $connection->table('personal_access_tokens')->count();
                }
            } else {
                $differences = SchemaSnapshot::differences(SchemaSnapshot::capture($connection));
                if ($differences !== []) {
                    $connection->rollBack();
                    $this->error('Schema differs from v1: '.implode(', ', $differences));

                    return self::FAILURE;
                }
                $blockers['users_with_duplicate_cash'] = (int) $connection->selectOne("SELECT count(*) AS total FROM (SELECT user_id FROM public.accounts WHERE account_type = 'CASH' GROUP BY user_id HAVING count(*) > 1) duplicates")->total;
            }
            $connection->rollBack();
            foreach ($blockers as $name => $count) {
                $this->line($name.': '.$count);
            }
            if (array_sum($blockers) > 0) {
                $this->error('Data blockers found. No changes. Resolve explicitly and run the check again.');

                return self::FAILURE;
            }
            $this->info('Read-only checks passed. No changes. Recheck in a maintenance window before execution.');

            return self::SUCCESS;
        } catch (Throwable $exception) {
            if ($connection->transactionLevel() > 0) {
                $connection->rollBack();
            }
            $this->error('Read-only checks failed ('.get_class($exception).'). No changes.');

            return self::FAILURE;
        }
    }
}
