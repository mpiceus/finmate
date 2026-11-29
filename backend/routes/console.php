<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

Schedule::command('finmate:materialize-recurring')
    ->dailyAt('00:05')
    ->timezone('Asia/Ho_Chi_Minh')
    ->withoutOverlapping();

Schedule::command('finmate:snapshot-budget-goals')
    ->dailyAt('00:10')
    ->timezone('Asia/Ho_Chi_Minh')
    ->withoutOverlapping();
