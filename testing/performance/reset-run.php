<?php
if(PHP_SAPI!=='cli'||getenv('PER_CONFIRM')!=='testing-per'||getenv('PER_DB_HOST')!=='ep-twilight-dawn-azbxop2m.c-3.ap-southeast-1.aws.neon.tech'||!getenv('PER_DB_PASSWORD')) exit(1);
$db=new PDO('pgsql:host='.getenv('PER_DB_HOST').';port=5432;dbname=neondb;sslmode=require','neondb_owner',getenv('PER_DB_PASSWORD'),[PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION]);
$db->beginTransaction();
try {
$n=$db->exec("DELETE FROM transactions t USING accounts a, users u WHERE t.account_id=a.account_id AND a.user_id=u.user_id AND u.email LIKE 'per-v2-%@example.com' AND t.note LIKE 'PER-RUN-%' AND t.transaction_type='INCOME'");
$db->commit(); echo "Removed $n workload writes\n";
} catch(Throwable $e){$db->rollBack();throw $e;}
