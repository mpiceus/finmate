<?php
if (PHP_SAPI !== 'cli' || getenv('PER_CONFIRM') !== 'testing-per' || getenv('PER_DB_HOST') !== 'ep-twilight-dawn-azbxop2m.c-3.ap-southeast-1.aws.neon.tech' || !getenv('PER_DB_PASSWORD')) { fwrite(STDERR,"Refusing DB verification without testing-per confirmation and credentials.\n"); exit(2); }
$n = filter_var($argv[1] ?? '200', FILTER_VALIDATE_INT, ['options'=>['min_range'=>1,'max_range'=>200]]);
if (!$n || !extension_loaded('pdo_pgsql')) exit(2);
$db = new PDO('pgsql:host='.getenv('PER_DB_HOST').';port=5432;dbname=neondb;sslmode=require','neondb_owner',getenv('PER_DB_PASSWORD'),[PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION]);
$checks = [
 'users' => "SELECT count(*) FROM users WHERE email LIKE 'per-v2-%@example.com'",
 'accounts' => "SELECT count(*) FROM accounts a JOIN users u USING(user_id) WHERE u.email LIKE 'per-v2-%@example.com'",
 'categories' => "SELECT count(*) FROM categories c JOIN users u USING(user_id) WHERE u.email LIKE 'per-v2-%@example.com'",
 'transactions' => "SELECT count(*) FROM transactions t JOIN accounts a USING(account_id) JOIN users u USING(user_id) WHERE u.email LIKE 'per-v2-%@example.com' AND t.note LIKE 'PER-SEED-%'",
 'budgets' => "SELECT count(*) FROM budgets b JOIN users u USING(user_id) WHERE u.email LIKE 'per-v2-%@example.com' AND b.name='PER Monthly'",
 'goals' => "SELECT count(*) FROM saving_goals g JOIN users u USING(user_id) WHERE u.email LIKE 'per-v2-%@example.com' AND g.name='PER Goal'",
 'recurring' => "SELECT count(*) FROM recurring_schedules r JOIN accounts a USING(account_id) JOIN users u USING(user_id) WHERE u.email LIKE 'per-v2-%@example.com' AND r.name='PER Monthly Bill'",
 'ownership_or_type_violations' => "SELECT count(*) FROM transactions t JOIN accounts a USING(account_id) LEFT JOIN categories c USING(category_id) WHERE a.user_id IN (SELECT user_id FROM users WHERE email LIKE 'per-v2-%@example.com') AND t.note LIKE 'PER-SEED-%' AND ((t.transaction_type='INCOME' AND (c.user_id IS DISTINCT FROM a.user_id OR c.category_type IS DISTINCT FROM 'INCOME')) OR (t.transaction_type='EXPENSE' AND (c.user_id<>a.user_id OR c.category_type IS DISTINCT FROM 'EXPENSE')))",
 'negative_timeline_accounts' => "WITH events AS (SELECT a.account_id,a.initial_balance + SUM(CASE WHEN t.transaction_type='INCOME' AND t.account_id=a.account_id THEN t.amount WHEN t.transaction_type IN ('EXPENSE','TRANSFER') AND t.account_id=a.account_id THEN -t.amount WHEN t.transaction_type='TRANSFER' AND t.destination_account_id=a.account_id THEN t.amount ELSE 0 END) OVER (PARTITION BY a.account_id ORDER BY t.transaction_date,t.transaction_id) balance FROM accounts a JOIN transactions t ON t.account_id=a.account_id OR t.destination_account_id=a.account_id WHERE a.user_id IN (SELECT user_id FROM users WHERE email LIKE 'per-v2-%@example.com') AND t.status='COMPLETED' AND t.note LIKE 'PER-SEED-%') SELECT count(DISTINCT account_id) FROM events WHERE balance<0",
];
$result=[]; foreach($checks as $name=>$sql) $result[$name]=(int)$db->query($sql)->fetchColumn();
$expected=['users'=>$n,'accounts'=>$n*2,'categories'=>$n*10,'transactions'=>$n*1000,'budgets'=>$n,'goals'=>$n,'recurring'=>$n,'ownership_or_type_violations'=>0,'negative_timeline_accounts'=>0];
$ok=true; foreach($expected as $k=>$v) if($result[$k]!==$v){$ok=false;}
$result['expected']=$expected; $result['ok']=$ok; echo json_encode($result,JSON_PRETTY_PRINT|JSON_UNESCAPED_SLASHES),PHP_EOL; exit($ok?0:1);
