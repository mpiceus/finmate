<?php
// Local CLI only. No application bootstrap or production .env loading.
if (PHP_SAPI !== 'cli') exit(1);
$host = 'ep-twilight-dawn-azbxop2m.c-3.ap-southeast-1.aws.neon.tech';
if (getenv('PER_DB_HOST') !== $host || getenv('PER_CONFIRM') !== 'testing-per') {
    exit("Refusing: explicit testing-per host and confirmation required.\n");
}
$password = getenv('PER_DB_PASSWORD');
$fixturePassword = getenv('PER_USER_PASSWORD');
if (!$password || !$fixturePassword || strlen($fixturePassword)<12) exit("Missing credentials or fixture password too short.\n");
$n = filter_var($argv[1] ?? '10', FILTER_VALIDATE_INT, ['options'=>['min_range'=>1,'max_range'=>200]]);
if (!$n) exit("User count must be 1..200.\n");
$db = new PDO("pgsql:host=$host;port=5432;dbname=neondb;sslmode=require", 'neondb_owner', $password, [PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION]);
$db->beginTransaction();
try {
    $db->exec("LOCK TABLE users, accounts, categories, transactions IN SHARE ROW EXCLUSIVE MODE");
    if ((int)$db->query("SELECT count(*) FROM users WHERE email <> 'per-probe@example.com'")->fetchColumn() !== 0) throw new RuntimeException('Database contains existing users; refusing to overwrite or append.');
    if ((int)$db->query("SELECT count(*) FROM migrations")->fetchColumn() !== 8) throw new RuntimeException('Unexpected migration count.');
    $user=$db->prepare("INSERT INTO users(full_name,email,password_hash) VALUES (?,?,?) RETURNING user_id");
    $account=$db->prepare("INSERT INTO accounts(user_id,account_name,account_type,initial_balance,created_at) VALUES (?,?,?,10000000,CURRENT_TIMESTAMP - interval '90 days') RETURNING account_id");
    $cat=$db->prepare("INSERT INTO categories(user_id,category_name,category_type,need_type) VALUES (?,?,?,?) RETURNING category_id");
    $txn=$db->prepare("INSERT INTO transactions(account_id,category_id,transaction_type,amount,transaction_date,note) SELECT CASE WHEN g%2=0 THEN CAST(? AS bigint) ELSE CAST(? AS bigint) END, CASE WHEN g%5=0 THEN CAST(? AS bigint) ELSE CAST(? AS bigint) END, CASE WHEN g%5=0 THEN 'INCOME' ELSE 'EXPENSE' END, CASE WHEN g%5=0 THEN 100000 ELSE 10000 END, CURRENT_DATE - (g%90)*interval '1 day', 'PER-V2-' || g FROM generate_series(1,1000) g");
    for($i=1;$i<=$n;$i++){
        $email=sprintf('per-v2-%03d@example.com',$i);
        $user->execute(["Performance $i",$email,password_hash($fixturePassword,PASSWORD_BCRYPT)]);
        $uid=$user->fetchColumn();
        $account->execute([$uid,'PER Cash','CASH']); $cash=$account->fetchColumn();
        $account->execute([$uid,'PER Bank','REGULAR']); $bank=$account->fetchColumn();
        $cat->execute([$uid,'PER Salary','INCOME',null]); $income=$cat->fetchColumn();
        $cat->execute([$uid,'PER Food','EXPENSE','ESSENTIAL']); $expense=$cat->fetchColumn();
        for($j=1;$j<=8;$j++) $cat->execute([$uid,"PER Expense $j",'EXPENSE','WANT']);
        $txn->execute([$cash,$bank,$income,$expense]);
    }
    $check=$db->query("SELECT count(*) FROM (SELECT u.user_id FROM users u JOIN accounts a USING(user_id) JOIN transactions t USING(account_id) WHERE u.email LIKE 'per-v2-%@example.com' GROUP BY u.user_id HAVING count(*)=1000) q")->fetchColumn();
    if ((int)$check !== $n) throw new RuntimeException('Fixture count mismatch');
    $db->commit();
    echo "Created $n users, ".($n*1000)." transactions.\n";
} catch(Throwable $e) { if($db->inTransaction()) $db->rollBack(); fwrite(STDERR,$e->getMessage()."\n"); exit(1); }
