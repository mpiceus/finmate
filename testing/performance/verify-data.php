<?php
if(PHP_SAPI!=='cli'||getenv('PER_CONFIRM')!=='testing-per'||getenv('PER_DB_HOST')!=='ep-twilight-dawn-azbxop2m.c-3.ap-southeast-1.aws.neon.tech'||!getenv('PER_DB_PASSWORD')) exit(1);
$db=new PDO('pgsql:host='.getenv('PER_DB_HOST').';port=5432;dbname=neondb;sslmode=require','neondb_owner',getenv('PER_DB_PASSWORD'),[PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION]);
$r=$db->query("SELECT u.email,count(t.transaction_id) AS transactions, count(*) FILTER (WHERE t.note LIKE 'PER-RUN-%') AS writes FROM users u LEFT JOIN accounts a USING(user_id) LEFT JOIN transactions t USING(account_id) WHERE u.email LIKE 'per-v2-%@example.com' GROUP BY u.email ORDER BY u.email")->fetchAll(PDO::FETCH_ASSOC);
echo json_encode($r,JSON_PRETTY_PRINT),PHP_EOL;
if(!$r) exit(1);
foreach($r as $row) if((int)$row['transactions']-(int)$row['writes']!==1000) exit(2);
