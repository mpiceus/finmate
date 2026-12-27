<?php
// Explicitly scoped Neon testing-per fixture seeder. Never loads application .env.
if (PHP_SAPI !== 'cli') { exit(1); }
$host = 'ep-twilight-dawn-azbxop2m.c-3.ap-southeast-1.aws.neon.tech';
if (getenv('PER_DB_HOST') !== $host || getenv('PER_CONFIRM') !== 'testing-per') {
    fwrite(STDERR, "Refusing: testing-per hostname and confirmation are required.\n"); exit(2);
}
$password = getenv('PER_DB_PASSWORD');
$fixturePassword = getenv('PER_USER_PASSWORD');
$quotaBytes = filter_var(getenv('PER_DB_MAX_BYTES'), FILTER_VALIDATE_INT);
if (!$password || !$fixturePassword || strlen($fixturePassword) < 12) { fwrite(STDERR, "Missing DB/user password or user password shorter than 12 chars.\n"); exit(2); }
if (!$quotaBytes || $quotaBytes < 100000000) { fwrite(STDERR, "Set PER_DB_MAX_BYTES to the verified testing-per storage quota in bytes before seeding.\n"); exit(2); }
$n = filter_var($argv[1] ?? '10', FILTER_VALIDATE_INT, ['options' => ['min_range' => 1, 'max_range' => 200]]);
if (!$n) { fwrite(STDERR, "User count must be 1..200.\n"); exit(2); }
if (!extension_loaded('pdo_pgsql')) { fwrite(STDERR, "pdo_pgsql is required.\n"); exit(2); }
$db = new PDO("pgsql:host=$host;port=5432;dbname=neondb;sslmode=require", 'neondb_owner', $password, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_EMULATE_PREPARES => false]);
$identity = $db->query("SELECT current_database() db, inet_server_addr()::text server, pg_database_size(current_database()) bytes")->fetch(PDO::FETCH_ASSOC);
if ($identity['db'] !== 'neondb' || !$identity['server']) { throw new RuntimeException('Unexpected database identity.'); }
$used = (int)$identity['bytes'];
// Conservative capacity gate: the fixture has 200k rows and indexes; reserve 25% headroom.
$estimated = $n * 1000 * 1000 + $n * 100000;
if ($used + $estimated > (int)($quotaBytes * 0.75)) { throw new RuntimeException('Quota gate failed: estimated fixture plus current database exceeds 75% of verified quota.'); }

    $outside = (int)$db->query("SELECT count(*) FROM users WHERE email <> 'per-probe@example.com' AND email NOT LIKE 'per-v2-%@example.com'")->fetchColumn();
if ($outside !== 0) { throw new RuntimeException('Non-fixture users exist; refusing to seed this copied database.'); }
$already = (int)$db->query("SELECT count(*) FROM users WHERE email LIKE 'per-v2-%@example.com'")->fetchColumn();
if ($already !== 0) { throw new RuntimeException('Fixture rows already exist; use the reviewed fixture-only reset before reseeding.'); }
$expectedMigrations = (int)$db->query('SELECT count(*) FROM migrations')->fetchColumn();
if ($expectedMigrations < 8) { throw new RuntimeException('Unexpected migration history.'); }
$db->beginTransaction();
try {
    $db->exec('LOCK TABLE users, accounts, categories, transactions, budgets, saving_goals, recurring_schedules IN SHARE ROW EXCLUSIVE MODE');
    if ((int)$db->query("SELECT count(*) FROM users WHERE email <> 'per-probe@example.com'")->fetchColumn() !== 0) throw new RuntimeException('Unexpected existing users after lock');
    $db->exec('SET LOCAL TIME ZONE \'UTC\'');
    $user = $db->prepare('INSERT INTO users(full_name,email,password_hash) VALUES (?,?,?) RETURNING user_id');
    $account = $db->prepare("INSERT INTO accounts(user_id,account_name,account_type,bank_name,bank_account_number,initial_balance,created_at) VALUES (?,?,?,?,?,?,CURRENT_DATE - interval '91 days') RETURNING account_id");
    $cat = $db->prepare('INSERT INTO categories(user_id,category_name,category_type,need_type) VALUES (?,?,?,?) RETURNING category_id');
    $txn = $db->prepare("INSERT INTO transactions(account_id,category_id,transaction_type,amount,transaction_date,note,status)
      SELECT CASE WHEN g%2=0 THEN CAST(? AS bigint) ELSE CAST(? AS bigint) END,
        CASE WHEN g%5=0 THEN CAST(? AS bigint) ELSE CAST(? AS bigint) END,
        CASE WHEN g%5=0 THEN 'INCOME' ELSE 'EXPENSE' END,
        CASE WHEN g%5=0 THEN 80000 + (g%11)*1000 ELSE 5000 + (g%21)*1000 END,
        (CURRENT_DATE - 1 - ((g*17)%89)) + time '12:00',
        'PER-SEED-' || ? || '-' || g, 'COMPLETED' FROM generate_series(1,1000) g");
    $budget = $db->prepare("INSERT INTO budgets(user_id,name,limit_amount,start_date,end_date) VALUES (?, 'PER Monthly', 20000000, date_trunc('month',CURRENT_DATE)::date, (date_trunc('month',CURRENT_DATE)+interval '1 month - 1 day')::date)");
    $goal = $db->prepare("INSERT INTO saving_goals(user_id,name,target_amount,start_date,deadline) VALUES (?, 'PER Goal', 50000000, CURRENT_DATE, CURRENT_DATE+180)");
    $recurring = $db->prepare("INSERT INTO recurring_schedules(account_id,category_id,name,transaction_type,amount,frequency,start_date,next_occurrence) VALUES (?,?,'PER Monthly Bill','EXPENSE',100000,'MONTHLY',CURRENT_DATE+1,CURRENT_DATE+1)");
    for ($i=1; $i<=$n; $i++) {
        $user->execute(["Performance $i", sprintf('per-v2-%03d@example.com',$i), password_hash($fixturePassword,PASSWORD_BCRYPT)]); $uid=(int)$user->fetchColumn();
        $account->execute([$uid,'PER Cash','CASH',null,null,'30000000.00']); $cash=(int)$account->fetchColumn();
        $account->execute([$uid,'PER Bank','REGULAR','PER Test Bank',sprintf('PER%09d',$i),'10000000.00']); $bank=(int)$account->fetchColumn();
        $cat->execute([$uid,'PER Salary','INCOME',null]); $income=(int)$cat->fetchColumn();
        $expenses=[];
        for($j=1;$j<=9;$j++){ $cat->execute([$uid,"PER Expense $j",'EXPENSE','WANT']); $expenses[]=(int)$cat->fetchColumn(); }
        // g%5==0 selects income; other rows rotate over all 9 owned expense categories.
        $txn->execute([$cash,$bank,$income,$expenses[0],sprintf('U%03d',$i)]);
        // Reassign category deterministically across all nine expense categories without changing ownership/type.
        $q=$db->prepare("UPDATE transactions t SET category_id=c.category_id FROM categories c JOIN accounts a ON a.user_id=c.user_id WHERE t.account_id=a.account_id AND a.user_id=? AND t.transaction_type='EXPENSE' AND c.category_type='EXPENSE' AND c.category_name='PER Expense ' || (((substring(t.note from '[0-9]+$')::int - 1)%9)+1)::text");
        $q->execute([$uid]);
        $budget->execute([$uid]); $goal->execute([$uid]); $recurring->execute([$cash,$expenses[0]]);
    }
    $bad=(int)$db->query("SELECT count(*) FROM transactions t JOIN accounts a USING(account_id) LEFT JOIN categories c USING(category_id) WHERE t.note LIKE 'PER-SEED-%' AND (c.user_id IS DISTINCT FROM a.user_id OR c.category_type IS DISTINCT FROM t.transaction_type)")->fetchColumn();
    if($bad) throw new RuntimeException('Fixture ownership/type mismatch');
    if((int)$db->query("SELECT pg_database_size(current_database())")->fetchColumn() > (int)($quotaBytes*0.75)) throw new RuntimeException('Actual database size exceeds safety threshold');
    $db->commit();
    printf("Created %d users, %d accounts, %d categories, %d transactions, %d budgets, %d goals, %d recurring schedules.\n",$n,$n*2,$n*10,$n*1000,$n,$n,$n);
} catch (Throwable $e) { if($db->inTransaction()) $db->rollBack(); fwrite(STDERR,$e->getMessage()."\n"); exit(1); }
