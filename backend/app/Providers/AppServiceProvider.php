<?php

namespace App\Providers;

use App\Contracts\DefaultCategoryProvisioner;
use App\Contracts\GoogleIdTokenVerifier;
use App\Services\DefaultCategoryService;
use App\Services\GoogleTokenVerifier;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        $this->app->bind(GoogleIdTokenVerifier::class, GoogleTokenVerifier::class);
        $this->app->bind(DefaultCategoryProvisioner::class, DefaultCategoryService::class);
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        RateLimiter::for('auth', fn (Request $request): Limit => Limit::perMinute(10)->by($request->ip()));
    }
}
