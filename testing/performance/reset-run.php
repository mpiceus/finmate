<?php
if (PHP_SAPI !== 'cli' || getenv('PER_CONFIRM') !== 'testing-per' || getenv('PER_DB_HOST') !== 'ep-twilight-dawn-azbxop2m.c-3.ap-southeast-1.aws.neon.tech' || !getenv('PER_DB_PASSWORD')) { fwrite(STDERR,"Refusing reset without testing-per confirmation and credentials.\n"); exit(2); }
$run = $argv[1] ?? '';
if (!preg_match('/^[A-Za-z0-9_-]{8,80}$/',$run)) { fwrite(STDERR,"Pass the exact run ID to remove, e.g. 20261227-101530-123. No wildcard reset is supported.\n"); exit(2); }
$db=new PDO('pgsql:host='.getenv('PER_DB_HOST').';port=5432;dbname=neondb;sslmode=require','neondb_owner',getenv('PER_DB_PASSWORD'),[PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION]);
$db->beginTransaction();
try {
 $q=$db->prepare("DELETE FROM transactions t USING accounts a, users u WHERE t.account_id=a.account_id AND a.user_id=u.user_id AND u.email LIKE 'per-v2-%@example.com' AND left(t.note,length(?)) = ? AND t.transaction_type='INCOME' AND t.status='COMPLETED'");
 $prefix='PER-RUN-'.$run.'-'; $q->execute([$prefix,$prefix]); $n=$q->rowCount(); $db->commit();
 echo "Removed $n completed income writes for run $run from synthetic users. Fixture data was preserved.\n";
} catch(Throwable $e) { if($db->inTransaction()) $db->rollBack(); fwrite(STDERR,$e->getMessage()."\n"); exit(1); }
