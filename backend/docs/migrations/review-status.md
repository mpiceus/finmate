# FinMate migration preparation — 2026-10-22

Status: completed. See `README.md` for the final review report, validation evidence and proposed Neon commands. This file preserves the initial inspection findings; the proposed work below has now been implemented and tested.

## Neon inspection

`scripts/inspect-schema.php` uses a repeatable-read READ ONLY transaction, catalog SELECT queries, then rollback. It fetches no business rows. No DDL, DML, migration installation or migrations were executed.

Full metadata and capture timestamp: `neon-schema-before.json`.

- PostgreSQL 18.6, schema public.
- Eight tables: users, accounts, categories, budgets, saving_goals, goal_contributions, recurring_schedules, transactions.
- 68 columns, 46 PK/FK/UNIQUE/CHECK constraints, 9 indexes, 8 identity sequences.
- Primary keys use bigint GENERATED ALWAYS AS IDENTITY.
- No application triggers, functions, views or RLS policies were found.
- No public.migrations table exists. No Laravel migrations are recorded there; this does not establish whether equivalent SQL was previously executed manually.

## Existing migrations

Only the three Laravel skeleton migrations exist: create_users_table (also password_reset_tokens and sessions), create_cache_table (also cache_locks), and create_jobs_table (also job_batches and failed_jobs).

The skeleton users migration conflicts with FinMate users, including id versus user_id. Do not run it against Neon. Existing migration files remain unchanged pending the source documents. Note that composer setup also invokes migrations.

## Initial design (subsequently implemented; final details in README.md)

1. Obtain exact code-tạo-db-(v1).txt and FinMate_API_Spec_Phase1.md; neither is present in this workspace.
2. Import SQL v1 into a separate empty PostgreSQL database. Compare columns, precision, nullability, defaults, identity semantics, sequence ownership/settings, constraints/actions, indexes, triggers/functions and views with Neon. Report any drift before adoption.
3. Replace the conflicting unexecuted skeleton migrations with an explicit v1 baseline preserving PostgreSQL semantics. Determine framework support tables from Phase 1 requirements. Do not substitute hasTable guards for schema verification.
4. Implement a baseline adoption command with a read-only preview by default. Explicit apply must verify the schema before creating the migrations repository and recording baseline names, without invoking baseline up() or changing business tables. Repository creation and recording are Neon writes requiring user approval.
5. Keep additions separate and in a later batch. Prevent rollback of an adopted baseline while allowing rollback of additions.
6. Test on isolated PostgreSQL databases: empty -> baseline -> additions -> rollback additions -> reapply; SQL v1 -> baseline adoption -> additions -> rollback additions. Test drift rejection, repeat adoption, constraints and preservation of existing rows.
7. Supply exact Neon commands after implementation and successful testing. No runnable adoption or Phase 1 command is available yet.

## Initial environment findings (resolved)

PHP 8.2.12 and pdo_pgsql are available. PostgreSQL 18.6 portable was subsequently downloaded from EDB into the ignored workspace test directory and started only on 127.0.0.1:55432. Integration tests use that isolated cluster, not SQLite or Neon.

SQL v1 comparison, baseline/adoption implementation, Phase 1 migrations, integration/rollback tests and proposed Neon commands are complete. No API work was started. No Neon schema or migration history was modified. User review and approval remain pending.
