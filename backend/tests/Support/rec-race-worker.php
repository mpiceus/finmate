<?php

require __DIR__.'/../../vendor/autoload.php';
$app = require __DIR__.'/../../bootstrap/app.php';
$app->make(\Illuminate\Contracts\Console\Kernel::class)->bootstrap();
[$script, $dir, $index, $action, $user, $schedule, $occurrence] = $argv;
\Carbon\CarbonImmutable::setTestNow(\Carbon\CarbonImmutable::parse('2026-11-15 12:00:00', config('finmate.business_timezone')));
config(['finmate.recurring_forecast_days' => $action === 'materialize30' || $action === 'pause' ? 30 : 1]);
$pid = \Illuminate\Support\Facades\DB::selectOne('select pg_backend_pid() as pid')->pid;
file_put_contents($dir.'/ready-'.$index, (string) $pid);
$deadline = microtime(true) + 20;
while (! is_file($dir.'/go')) {
    if (microtime(true) > $deadline) {
        throw new RuntimeException('Barrier timeout');
    }
    usleep(10000);
}

if (in_array($action, ['forecastBalance', 'forecastActual'], true)) {
    $hit = false;
    \Illuminate\Support\Facades\DB::listen(function ($query) use ($action, $dir, &$hit): void {
        $sql = strtolower($query->sql);
        $match = $action === 'forecastBalance'
            ? str_contains($sql, 'as current_balance')
            : str_contains($sql, 'from "transactions"') && str_contains($sql, '"transaction_date" >');
        if ($hit || ! $match) { return; }
        $hit = true;
        touch($dir.'/forecast-read');
        $deadline = microtime(true) + 20;
        while (! is_file($dir.'/mutation-done')) {
            if (microtime(true) > $deadline) { throw new RuntimeException('Forecast read barrier timeout'); }
            usleep(10000);
        }
    });
    $data = app(\App\Services\RecurringForecastService::class)->forecast((int) $user);
    if (! $hit) { throw new RuntimeException('Forecast query barrier not reached'); }
    echo json_encode($data, JSON_THROW_ON_ERROR);
    exit;
}

if (in_array($action, ['materialize', 'materialize30'], true)) {
    app(\App\Services\OccurrenceMaterializationService::class)->materializeForUser((int) $user);
    echo json_encode(['status' => 200]);
    exit;
}
$path = match ($action) {
    'apiMaterialize' => '/api/v1/recurring-occurrences/materialization',
    'pause' => '/api/v1/recurring-schedules/'.$schedule.'/pause',
    'skip' => '/api/v1/recurring-occurrences/'.$occurrence.'/skip',
    default => '/api/v1/recurring-occurrences/'.$occurrence.'/confirmation',
};
$payload = match ($action) {
    'confirm100' => ['amount' => '100000'],
    'confirm200' => ['amount' => '200000'],
    default => [],
};
$request = \Illuminate\Http\Request::create($path, 'POST', [], [], [], ['HTTP_ACCEPT' => 'application/json', 'CONTENT_TYPE' => 'application/json', 'HTTP_AUTHORIZATION' => 'Bearer '.getenv('REC_RACE_TOKEN')], json_encode($payload));
$response = $app->make(\Illuminate\Contracts\Http\Kernel::class)->handle($request);
$data = json_decode($response->getContent(), true);
echo json_encode(['status' => $response->getStatusCode(), 'transaction_id' => $data['data']['transaction']['transaction_id'] ?? null]);
