<?php

namespace Tests\Feature;

use App\Http\Controllers\Api\V1\TransactionController;
use App\Http\Controllers\Api\V1\TransactionScanController;
use App\Models\Category;
use App\Models\User;
use App\Services\AccountBalanceService;
use App\Services\AiScan\AiScanCategoryContext;
use App\Services\CategoryAvailabilityService;
use App\Services\TransactionService;
use GuzzleHttp\Exception\ConnectException;
use Illuminate\Contracts\Console\Kernel;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Database\PostgresConnection;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Bootstrap\LoadConfiguration;
use Illuminate\Foundation\Testing\TestCase;
use Illuminate\Http\Client\Request as ClientRequest;
use Illuminate\Http\Request;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Laravel\Sanctum\Sanctum;
use PDO;
use PDOStatement;
use PHPUnit\Framework\Attributes\DataProvider;

final class TransactionScanApiTest extends TestCase
{
    private const PATH = '/api/v1/transactions/scan';

    private const UPSTREAM = 'http://127.0.0.1:8001/internal/v1/transactions/scan';

    private const MULTIPART = ['Content-Type' => 'multipart/form-data; boundary=fixture', 'Accept' => 'application/json'];

    private array $rows = [];

    private int $categoryReads = 0;

    public function createApplication(): Application
    {
        $app = require __DIR__.'/../../bootstrap/app.php';
        $app->useEnvironmentPath(__DIR__)->loadEnvironmentFrom('.env.ai-scan-disabled');
        $this->traitsUsedByTest = array_flip(class_uses_recursive(self::class));
        if (is_file($app->getCachedConfigPath()) || is_file($app->getCachedRoutesPath())) {
            throw new \RuntimeException('AI scan tests require isolated, uncached configuration and routes.');
        }
        $app->afterBootstrapping(LoadConfiguration::class, static function (Application $app): void {
            $app['config']->set([
                'database.default' => 'ai_scan_database_disabled',
                'database.connections' => [],
                'cache.default' => 'array',
                'session.driver' => 'array',
                'logging.default' => 'null',
            ]);
        });
        $app->make(Kernel::class)->bootstrap();

        return $app;
    }

    protected function setUp(): void
    {
        parent::setUp();
        self::assertSame([], config('database.connections'));
        self::assertSame('ai_scan_database_disabled', config('database.default'));

        config([
            'services.ai_scan.enabled' => true,
            'services.ai_scan.url' => 'http://127.0.0.1:8001',
            'services.ai_scan.token' => 'synthetic-internal-secret',
            'services.ai_scan.connect_timeout' => 5,
            'services.ai_scan.timeout' => 85,
            'services.ai_scan.rate_per_minute' => 5,
            'services.ai_scan.rate_store' => 'array',
        ]);
        Http::preventStrayRequests();

        $source = $this->getMockBuilder(AiScanCategoryContext::class)
            ->setConstructorArgs([new CategoryAvailabilityService])
            ->onlyMethods(['loadCategories'])->getMock();
        $source->method('loadCategories')->willReturnCallback(function (User $user): Collection {
            self::assertNotNull($user->getKey());
            $this->categoryReads++;

            return new Collection($this->rows);
        });
        $this->instance(AiScanCategoryContext::class, $source);
    }

    public function test_route_is_authenticated_and_does_not_replace_transaction_routes(): void
    {
        $this->post(self::PATH)->assertUnauthorized()->assertJsonPath('success', false);
        $this->post(self::PATH, [], self::MULTIPART)->assertUnauthorized()->assertJsonPath('success', false);
        $routes = app('router')->getRoutes();
        $scan = $routes->match(Request::create(self::PATH, 'POST'));
        self::assertSame(TransactionScanController::class, $scan->getControllerClass());
        self::assertContains('auth:sanctum', $scan->gatherMiddleware());
        self::assertSame('store', $routes->match(Request::create('/api/v1/transactions', 'POST'))->getActionMethod());
        $show = $routes->match(Request::create('/api/v1/transactions/14', 'GET'));
        self::assertSame(TransactionController::class, $show->getControllerClass());
        self::assertSame('show', $show->getActionMethod());
        $this->getJson(self::PATH)->assertMethodNotAllowed();
        Http::assertNothingSent();
        self::assertSame(0, $this->categoryReads);
    }

    #[DataProvider('badConfiguration')]
    public function test_fails_closed_before_reading_categories(string $name, mixed $value, string $code): void
    {
        $this->login();
        config([$name => $value]);
        $this->scan($this->image())->assertServiceUnavailable()->assertJsonPath('code', $code);
        Http::assertNothingSent();
        self::assertSame(0, $this->categoryReads);
    }

    public static function badConfiguration(): array
    {
        return [
            'disabled' => ['services.ai_scan.enabled', false, 'AI_SCAN_DISABLED'],
            'missing token' => ['services.ai_scan.token', '', 'AI_NOT_CONFIGURED'],
            'missing URL' => ['services.ai_scan.url', '', 'AI_NOT_CONFIGURED'],
            'non-loopback HTTP' => ['services.ai_scan.url', 'http://fixture.invalid', 'AI_NOT_CONFIGURED'],
            'token forwarding hazards' => ['services.ai_scan.url', 'https://fixture.invalid/?next=other', 'AI_NOT_CONFIGURED'],
            'DB cache forbidden' => ['services.ai_scan.rate_store', 'database', 'AI_NOT_CONFIGURED'],
            'empty timeout' => ['services.ai_scan.timeout', 0, 'AI_NOT_CONFIGURED'],
        ];
    }

    #[DataProvider('extensions')]
    public function test_full_scan_with_transport_contract_and_read_only_context(string $format): void
    {
        $this->login();
        $this->mock(TransactionService::class)->shouldNotReceive('create');
        $this->mock(AccountBalanceService::class)->shouldNotReceive('apply');
        $this->rows = [
            $this->category(10, 'Ăn uống'),
            $this->category(11, 'Khác', 10),
            $this->category(20, 'Giải trí'),
            $this->category(21, 'Khác', 20),
            $this->category(30, 'Người khác', user: 9),
            $this->category(31, 'Cha thuộc người khác', 30),
            $this->category(40, 'Đã ẩn', status: 'INACTIVE'),
            $this->category(41, 'Cha đã ẩn', 40),
            $this->category(42, 'Cha đã xóa', 101),
            $this->category(60, 'Không hỗ trợ', type: 'TRANSFER'),
        ];

        Http::fake([self::UPSTREAM => function (ClientRequest $request, array $options) use ($format) {
            self::assertSame(5, $options['connect_timeout']);
            self::assertSame(85, $options['timeout']);
            self::assertFalse($options['allow_redirects']);
            self::assertSame('POST', $request->method());
            self::assertSame(self::UPSTREAM, $request->url());
            self::assertTrue($request->hasHeader('Authorization', 'Bearer synthetic-internal-secret'));
            self::assertFalse($request->hasHeader('Authorization', 'Bearer synthetic-sanctum-secret'));
            self::assertFalse($request->hasHeader('X-Untrusted'));
            self::assertTrue($request->hasHeader('Accept', 'application/json'));
            self::assertStringContainsString('filename="scan.'.$format.'"', $request->body());
            self::assertStringNotContainsString('sensitive-client-filename', $request->body());
            $context = $this->sentContext($request);
            self::assertSame('vi-VN', $context['locale']);
            self::assertSame('Asia/Ho_Chi_Minh', $context['timezone']);
            self::assertSame(['Ăn uống', 'Khác', 'Giải trí', 'Khác'], array_column($context['categories'], 'label'));
            self::assertSame(['Ăn uống'], $context['categories'][1]['parent_path']);
            self::assertSame(['Giải trí'], $context['categories'][3]['parent_path']);
            self::assertCount(4, array_unique(array_column($context['categories'], 'key')));
            self::assertMatchesRegularExpression('/^[a-f0-9]{32}$/', $context['categories'][1]['key']);

            $body = $this->body($request, $context['categories'][1]['key']);
            $body['classification']['category_id'] = 999;
            $body['extracted']['raw_ocr'] = 'private-upstream-body';
            $body['account_id'] = 998;

            return Http::response($body);
        }]);

        $response = $this->scan($this->image($format), [
            'Authorization' => 'Bearer synthetic-sanctum-secret', 'X-Request-ID' => 'private-id', 'X-Untrusted' => 'no',
        ])->assertOk()
            ->assertJsonPath('data.extracted.amount', '174540.00')
            ->assertJsonPath('data.extracted.transaction_date', '2026-10-04T10:12:58Z')
            ->assertJsonPath('data.classification.category_id', 11)
            ->assertJsonPath('data.classification.category_name', 'Khác')
            ->assertJsonPath('data.requires_confirmation', true)
            ->assertJsonMissingPath('data.account_id')->assertJsonMissingPath('data.destination_account_id')
            ->assertJsonMissingPath('data.transaction_id')->assertJsonMissingPath('data.balance')
            ->assertJsonMissingPath('data.extracted.raw_ocr')->assertJsonMissingPath('data.classification.category_key');
        $response->assertHeader('X-Request-ID', $response->json('data.request_id'));
        self::assertNotSame('private-id', $response->json('data.request_id'));
        self::assertSame(2, $this->categoryReads);
        Http::assertSentCount(1);
    }

    public static function extensions(): array
    {
        return [['jpg'], ['png']];
    }

    public function test_category_query_is_owned_and_read_only_without_a_real_database(): void
    {
        $pdo = $this->createMock(PDO::class);
        $statement = $this->createMock(PDOStatement::class);
        $pdo->expects(self::once())->method('prepare')->with(self::callback(
            static fn (string $sql): bool => str_starts_with($sql, 'select ') && str_contains($sql, '"categories"."user_id" = ?'),
        ))->willReturn($statement);
        $statement->expects(self::once())->method('bindValue')->with(1, 7, PDO::PARAM_INT);
        $statement->expects(self::once())->method('execute')->willReturn(true);
        $statement->expects(self::once())->method('fetchAll')->willReturn([(object) [
            'category_id' => 11, 'user_id' => 7, 'category_name' => 'Ăn uống', 'category_type' => 'EXPENSE',
            'status' => 'ACTIVE', 'parent_category_id' => null,
        ]]);
        config(['database.connections.cp3_mock' => ['driver' => 'cp3_mock'], 'database.default' => 'cp3_mock']);
        DB::extend('cp3_mock', static fn () => new PostgresConnection($pdo));
        $context = (new AiScanCategoryContext(new CategoryAvailabilityService))->build($this->login());
        self::assertSame([['id' => 11, 'type' => 'EXPENSE']], array_values($context['keys']));
    }

    public function test_invalid_uploads_never_reach_the_upstream(): void
    {
        config(['services.ai_scan.rate_per_minute' => 20]);
        $this->login();

        $this->post(self::PATH, [], self::MULTIPART)->assertUnprocessable();
        $this->post(self::PATH, ['image' => 'https://fixture.invalid/remote.jpg'], self::MULTIPART)->assertUnprocessable();
        $this->postJson(self::PATH, ['image' => 'aW1hZ2U='])->assertUnsupportedMediaType();
        $this->post(self::PATH, ['image' => [$this->image(), $this->image()]], self::MULTIPART)->assertUnprocessable();
        $this->post(self::PATH, ['image' => $this->image(), 'upstream_url' => 'https://fixture.invalid'], self::MULTIPART)
            ->assertUnprocessable();
        $this->post(self::PATH.'?context=fixture', ['image' => $this->image()], self::MULTIPART)->assertUnprocessable();
        $this->scan(UploadedFile::fake()->createWithContent('looks-like.png', '%PDF-1.4'))->assertUnsupportedMediaType();
        $this->scan(UploadedFile::fake()->createWithContent('bad.jpg', "\xff\xd8\xff\xe0".str_repeat("\0", 64)))
            ->assertUnprocessable();
        $this->scan(UploadedFile::fake()->createWithContent('big.png', str_repeat('X', 1_000_001)))->assertStatus(413);

        $image = $this->image();
        $png = file_get_contents($image->getPathname());
        $header = 'IHDR'.pack('NN', 4_001, 3_000).substr($png, 24, 5);
        $oversized = substr($png, 0, 12).$header.pack('N', crc32($header)).substr($png, 33);
        $this->scan(UploadedFile::fake()->createWithContent('pixel.png', $oversized))->assertStatus(413);
        Http::assertNothingSent();
        self::assertSame(0, $this->categoryReads);
    }

    #[DataProvider('contextCases')]
    public function test_context_budgets_and_timezone(int $count, string $name, bool $limited): void
    {
        $user = $this->login();
        config(['finmate.business_timezone' => '+98:00']);
        for ($i = 1; $i <= $count; $i++) {
            $this->rows[] = $this->category($i, $name);
        }

        $builder = app(AiScanCategoryContext::class);
        $first = $builder->build($user);
        $second = $builder->build($user);
        self::assertSame($limited, $first['limited']);
        self::assertLessThanOrEqual(32768, strlen($first['json']));
        if (! $limited && $count > 0) {
            self::assertNotSame(array_keys($first['keys']), array_keys($second['keys']));
        }

        Http::fake([self::UPSTREAM => function (ClientRequest $request) use ($count, $limited) {
            $context = $this->sentContext($request);
            self::assertSame('UTC', $context['timezone']);
            self::assertCount($limited ? 0 : $count, $context['categories']);

            return Http::response($this->body($request, $limited ? 'unusable-key' : null));
        }]);

        $response = $this->scan($this->image())->assertOk()->assertJsonPath('data.classification.category_id', null);
        self::assertSame($limited, in_array('CATEGORY_CONTEXT_LIMITED', $response->json('data.warnings'), true));
        Http::assertSentCount(1);
    }

    public static function contextCases(): array
    {
        return [
            'empty' => [0, '', false], 'limit exact' => [100, 'Ăn uống', false], 'too many' => [101, 'Ăn uống', true],
            'UTF-8 byte limit' => [99, str_repeat('ế', 120), true], 'unsupported label length' => [1, str_repeat('a', 121), true],
            'label contains account number' => [1, 'Tài khoản 000111222333', true],
            'label contains email' => [1, 'synthetic@example.invalid', true],
        ];
    }

    #[DataProvider('staleCategories')]
    public function test_rejects_unusable_category_without_losing_extraction(string $change): void
    {
        $this->login();
        $this->rows = [$this->category(10, 'Ăn uống'), $this->category(11, 'Ăn ngoài', 10)];
        Http::fake([self::UPSTREAM => function (ClientRequest $request) use ($change) {
            $key = $this->sentContext($request)['categories'][1]['key'];
            $body = $this->body($request, $key);
            match ($change) {
                'deleted' => array_pop($this->rows),
                'unowned' => $this->rows[1]->user_id = 9,
                'parent archived' => $this->rows[0]->status = 'INACTIVE',
                'type changed' => $this->rows[1]->category_type = 'INCOME',
                'wrong response type' => $body['classification']['transaction_type'] = 'INCOME',
                'unknown key' => $body['classification']['category_key'] = 'some-other-request-key',
            };

            return Http::response($body);
        }]);

        $this->scan($this->image())->assertOk()
            ->assertJsonPath('data.extracted.amount', '174540.00')
            ->assertJsonPath('data.classification.category_id', null)
            ->assertJsonFragment(['warnings' => ['CATEGORY_UNRESOLVED']])
            ->assertJsonFragment(['missing_fields' => ['category_id']]);
    }

    public static function staleCategories(): array
    {
        return array_map(fn (string $case): array => [$case], [
            'deleted', 'unowned', 'parent archived', 'type changed', 'wrong response type', 'unknown key',
        ]);
    }

    public function test_date_only_and_foreign_currency_return_a_partial_draft(): void
    {
        $this->login();
        Http::fake([self::UPSTREAM => function (ClientRequest $request) {
            $body = $this->body($request, 'unusable-key');
            $body['extracted'] = [
                'amount' => '10.25', 'currency' => 'USD', 'transaction_date' => null,
                'observed_date' => '2024-02-29', 'note' => "Số tài khoản: 000111222333\nMã tham chiếu: SYN-REF",
            ];
            $body['classification']['transaction_type'] = 'TRANSFER';
            $body['warnings'] = ['OCR_PARTIAL_RESULT'];

            return Http::response($body);
        }]);

        $response = $this->scan($this->image())->assertOk()
            ->assertJsonPath('data.extracted.amount', null)->assertJsonPath('data.extracted.currency', 'USD')
            ->assertJsonPath('data.extracted.transaction_date', null)->assertJsonPath('data.extracted.observed_date', '2024-02-29')
            ->assertJsonPath('data.extracted.note', null)->assertJsonPath('data.classification.transaction_type', 'UNKNOWN')
            ->assertJsonPath('data.classification.category_id', null);
        self::assertSame(['amount', 'transaction_date', 'note', 'transaction_type', 'category_id'], $response->json('data.missing_fields'));
        self::assertSame([], array_diff([
            'OCR_PARTIAL_RESULT', 'CURRENCY_REVIEW_REQUIRED', 'DATE_TIME_REQUIRED',
            'NOTE_REVIEW_REQUIRED', 'TRANSACTION_TYPE_UNCERTAIN', 'CATEGORY_UNRESOLVED',
        ], $response->json('data.warnings')));
        $response->assertDontSee('000111222333')->assertDontSee('SYN-REF');
    }

    public function test_accepts_a_partial_draft_already_marked_unknown(): void
    {
        $this->login();
        Http::fake([self::UPSTREAM => function (ClientRequest $request) {
            $body = $this->body($request);
            $body['extracted']['amount'] = null;
            $body['extracted']['currency'] = null;
            $body['classification']['transaction_type'] = 'UNKNOWN';
            $body['warnings'] = ['AI_CLASSIFICATION_UNAVAILABLE'];

            return Http::response($body);
        }]);
        $this->scan($this->image())->assertOk()->assertJsonPath('data.classification.transaction_type', 'UNKNOWN')
            ->assertJsonPath('data.extracted.amount', null)->assertJsonPath('data.extracted.currency', null);
    }

    #[DataProvider('invalidPayloads')]
    public function test_invalid_upstream_json_and_fields_are_rejected(string $field, mixed $value): void
    {
        $this->login();
        Http::fake([self::UPSTREAM => function (ClientRequest $request) use ($field, $value) {
            if ($field === 'json') {
                return Http::response('{secret-upstream-data');
            }
            $body = $this->body($request);
            data_set($body, $field, $value);

            return Http::response($body);
        }]);

        $this->scan($this->image())->assertStatus(502)->assertJsonPath('code', 'AI_BAD_RESPONSE')->assertDontSee('secret-upstream-data');
        Http::assertSentCount(1);
    }

    public static function invalidPayloads(): array
    {
        return [
            ['json', null], ['requires_confirmation', false], ['request_id', 'another-request'],
            ['classification.transaction_type', 'EARNING'], ['classification.category_key', 'bad key'],
            ['classification.reason_code', []], ['missing_fields', ['raw_ocr']], ['warnings', ['bad code']],
            ['warnings', 'raw'], ['extracted', null], ['extracted.amount', 0.25], ['extracted.amount', '0.00'],
            ['extracted.amount', '-1'], ['extracted.amount', '10000000000000.01'], ['extracted.amount', '1.001'],
            ['extracted.amount', '1e5'], ['extracted.currency', 'vnd'], ['extracted.observed_date', '2025-02-29'],
            ['extracted.transaction_date', '2026-10-04T17:12:58+07:00'],
            ['extracted.transaction_date', '2026-10-04T25:00:00Z'],
            ['extracted.note', str_repeat('ế', 501)],
        ];
    }

    #[DataProvider('upstreamFailures')]
    public function test_upstream_errors_are_safe_and_not_retried(int $status, string $upstreamCode, int $publicStatus, string $code): void
    {
        $this->login();
        Http::fake([self::UPSTREAM => Http::response(
            ['code' => $upstreamCode, 'message' => 'secret-upstream-data'], $status, ['Location' => 'https://fixture.invalid/'],
        )]);

        $this->scan($this->image())->assertStatus($publicStatus)->assertJsonPath('code', $code)
            ->assertDontSee('secret-upstream-data')->assertDontSee('synthetic-internal-secret');
        Http::assertSentCount(1);
    }

    public static function upstreamFailures(): array
    {
        return [
            [302, '', 502, 'AI_BAD_RESPONSE'], [401, 'UNAUTHENTICATED', 503, 'AI_UPSTREAM_AUTH'],
            [413, 'IMAGE_TOO_LARGE', 413, 'IMAGE_TOO_LARGE'], [415, 'UNSUPPORTED_IMAGE_TYPE', 415, 'UNSUPPORTED_IMAGE_TYPE'],
            [422, 'OCR_UNREADABLE', 422, 'OCR_UNREADABLE'], [422, 'IMAGE_UNREADABLE', 422, 'IMAGE_UNREADABLE'],
            [422, 'VALIDATION_ERROR', 502, 'AI_BAD_RESPONSE'], [429, '', 503, 'PROVIDER_RATE_LIMITED'],
            [503, 'PROVIDER_RATE_LIMITED', 503, 'PROVIDER_RATE_LIMITED'], [500, '', 503, 'AI_UNAVAILABLE'],
            [503, 'OCR_PROVIDER_UNAVAILABLE', 503, 'AI_UNAVAILABLE'], [503, 'AI_BAD_RESPONSE', 502, 'AI_BAD_RESPONSE'],
            [503, 'AI_TIMEOUT', 504, 'AI_TIMEOUT'], [504, '', 504, 'AI_TIMEOUT'],
        ];
    }

    #[DataProvider('connectionFailures')]
    public function test_connection_errors_are_not_retried(int $errno, int $status, string $code): void
    {
        $this->login();
        $attempts = 0;
        Http::fake([self::UPSTREAM => function (ClientRequest $request) use ($errno, &$attempts) {
            $attempts++;
            throw new ConnectException('secret-upstream-data', $request->toPsrRequest(), null, ['errno' => $errno]);
        }]);
        $this->scan($this->image())->assertStatus($status)->assertJsonPath('code', $code)->assertDontSee('secret-upstream-data');
        self::assertSame(1, $attempts);
    }

    public static function connectionFailures(): array
    {
        return [[7, 503, 'AI_UNAVAILABLE'], [6, 503, 'AI_UNAVAILABLE'], [28, 504, 'AI_TIMEOUT']];
    }

    public function test_rate_limit_is_per_user_and_returns_retry_after(): void
    {
        config(['services.ai_scan.rate_per_minute' => 1]);
        Http::fake([self::UPSTREAM => fn (ClientRequest $request) => Http::response($this->body($request))]);
        $this->login();
        $this->scan($this->image())->assertOk();
        $response = $this->scan($this->image())->assertTooManyRequests()->assertJsonPath('code', 'AI_SCAN_RATE_LIMITED');
        self::assertGreaterThan(0, (int) $response->headers->get('Retry-After'));
        $this->login(8);
        $this->scan($this->image())->assertOk();
        Http::assertSentCount(2);
    }

    public function test_label_matching_user_name_is_not_sent(): void
    {
        $user = $this->login();
        $user->full_name = 'Khách thử nghiệm';
        $this->rows = [$this->category(1, 'Khách thử nghiệm')];
        $context = app(AiScanCategoryContext::class)->build($user);
        self::assertTrue($context['limited']);
        self::assertStringNotContainsString('Khách thử nghiệm', $context['json']);
    }

    public function test_file_rate_limit_store_without_database(): void
    {
        $this->login();
        $dir = sys_get_temp_dir().'/finmate-scan-test-'.bin2hex(random_bytes(8));
        config([
            'cache.stores.scan_test_file' => ['driver' => 'file', 'path' => $dir, 'lock_path' => $dir],
            'services.ai_scan.rate_store' => 'scan_test_file', 'services.ai_scan.rate_per_minute' => 1,
        ]);
        Http::fake([self::UPSTREAM => fn (ClientRequest $request) => Http::response($this->body($request))]);
        try {
            $this->scan($this->image())->assertOk();
            $this->scan($this->image())->assertTooManyRequests();
            Http::assertSentCount(1);
        } finally {
            app('files')->deleteDirectory($dir);
        }
    }

    public function test_mapping_logs_are_safe_and_keep_the_selected_child_id(): void
    {
        $this->login();
        $this->rows = [
            $this->category(10, 'Ăn uống'), $this->category(11, 'Khác', 10),
            $this->category(20, 'Giải trí'), $this->category(21, 'Khác', 20),
        ];
        Log::spy();
        Http::fake([self::UPSTREAM => function (ClientRequest $request) {
            $context = $this->sentContext($request);

            return Http::response($this->body($request, $context['categories'][1]['key']));
        }]);
        $response = $this->scan($this->image())->assertOk()
            ->assertJsonPath('data.classification.category_id', 11)
            ->assertJsonPath('data.requires_confirmation', true);
        $requestId = $response->json('data.request_id');
        Log::shouldHaveReceived('info')->with('transaction.scan.context', [
            'request_id' => $requestId, 'category_count' => 4, 'limited' => false,
        ])->once();
        Log::shouldHaveReceived('info')->with('transaction.scan.mapping', [
            'request_id' => $requestId, 'key_present' => true, 'key_known' => true,
            'mapped' => true, 'reason' => 'accepted',
        ])->once();
    }

    public function test_logs_contain_only_safe_metadata(): void
    {
        $this->login();
        Log::spy();
        Http::fake([self::UPSTREAM => Http::response(['message' => 'secret-upstream-payload'], 500)]);
        $this->scan($this->image(), ['Authorization' => 'Bearer secret-incoming-token'])
            ->assertServiceUnavailable()
            ->assertDontSee('secret-upstream-payload')->assertDontSee('secret-incoming-token');
        Log::shouldHaveReceived('log')->once()->withArgs(function (string $level, string $message, array $metadata) {
            self::assertSame('warning', $level);
            self::assertSame('transaction.scan', $message);
            self::assertSame(['request_id', 'status', 'duration_ms', 'code'], array_keys($metadata));
            self::assertSame('AI_UNAVAILABLE', $metadata['code']);

            return true;
        });
    }

    private function login(int $id = 7): User
    {
        $user = new User;
        $user->setAttribute('user_id', $id);
        Sanctum::actingAs($user);

        return $user;
    }

    private function scan(UploadedFile $file, array $headers = [])
    {
        return $this->post(self::PATH, ['image' => $file], [...self::MULTIPART, ...$headers]);
    }

    private function image(string $format = 'png'): UploadedFile
    {
        return UploadedFile::fake()->image('sensitive-client-filename.'.$format, 40, 30);
    }

    private function category(int $id, string $name, ?int $parent = null, int $user = 7, string $status = 'ACTIVE', string $type = 'EXPENSE'): Category
    {
        $category = new Category([
            'user_id' => $user, 'category_name' => $name, 'category_type' => $type,
            'status' => $status, 'parent_category_id' => $parent,
        ]);
        $category->setAttribute('category_id', $id);

        return $category;
    }

    private function sentContext(ClientRequest $request): array
    {
        self::assertMatchesRegularExpression('/multipart\/form-data; boundary=/', $request->header('Content-Type')[0]);
        self::assertSame(1, preg_match('/name="context"\r\n(?:[^\r\n]+\r\n)*\r\n([^\r\n]+)/', $request->body(), $matches));

        return json_decode($matches[1], true, 32, JSON_THROW_ON_ERROR);
    }

    private function body(ClientRequest $request, ?string $key = null): array
    {
        return [
            'request_id' => $request->header('X-Request-ID')[0],
            'extracted' => [
                'amount' => '174540.00', 'currency' => 'VND', 'transaction_date' => '2026-10-04T10:12:58Z',
                'observed_date' => '2026-10-04', 'note' => 'Thanh toán bữa trưa',
            ],
            'classification' => ['transaction_type' => 'EXPENSE', 'category_key' => $key, 'reason_code' => null],
            'missing_fields' => [], 'warnings' => [], 'requires_confirmation' => true,
        ];
    }
}
