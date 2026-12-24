<?php
require __DIR__.'/../../vendor/autoload.php';
$app=require __DIR__.'/../../bootstrap/app.php';
$kernel=$app->make(\Illuminate\Contracts\Http\Kernel::class);
$app->make(\Illuminate\Contracts\Console\Kernel::class)->bootstrap();
[, $dir,$i,$token,$uri,$json]=$argv;
touch($dir.'/ready'.$i);
$until=microtime(true)+20;
while (!is_file($dir.'/go')) { if(microtime(true)>$until) exit(2); usleep(1000); }
$request=\Illuminate\Http\Request::create($uri,'POST',[],[],[],['HTTP_AUTHORIZATION'=>'Bearer '.$token,'HTTP_ACCEPT'=>'application/json','CONTENT_TYPE'=>'application/json'],$json);
$start=microtime(true);
$response=$kernel->handle($request);
$end=microtime(true);
echo json_encode(['status'=>$response->getStatusCode(),'body'=>json_decode($response->getContent(),true),'start'=>$start,'end'=>$end]);
$kernel->terminate($request,$response);
