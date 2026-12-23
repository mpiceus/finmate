<?php

namespace Tests\Unit;

use App\Http\Requests\Account\StoreAccountRequest;
use App\Http\Requests\Account\UpdateAccountRequest;
use PHPUnit\Framework\TestCase;
use ReflectionMethod;

class AccountRequestNormalizationTest extends TestCase
{
    private function normalize(string $class, string $field, mixed $value): mixed
    {
        $request = $class::create('/', 'POST', [$field => $value]);
        (new ReflectionMethod($class, 'prepareForValidation'))->invoke($request);

        return $request->input($field);
    }

    public function test_tc_ut_acc_001(): void
    {
        $this->assertSame('BIDV', $this->normalize(StoreAccountRequest::class, 'account_name', '  BIDV  '));
    }

    public function test_tc_ut_acc_002(): void
    {
        $this->assertSame('VCB', $this->normalize(StoreAccountRequest::class, 'bank_name', '  VCB  '));
    }

    public function test_tc_ut_acc_003(): void
    {
        $this->assertSame('00123', $this->normalize(StoreAccountRequest::class, 'bank_account_number', '  00123  '));
    }

    public function test_tc_ut_acc_004(): void
    {
        $this->assertSame(123, $this->normalize(StoreAccountRequest::class, 'account_name', 123));
    }

    public function test_tc_ut_acc_005(): void
    {
        $this->assertSame(123, $this->normalize(StoreAccountRequest::class, 'bank_name', 123));
    }

    public function test_tc_ut_acc_006(): void
    {
        $this->assertSame(123, $this->normalize(StoreAccountRequest::class, 'bank_account_number', 123));
    }

    public function test_tc_ut_acc_007(): void
    {
        $this->assertSame('BIDV', $this->normalize(UpdateAccountRequest::class, 'account_name', '  BIDV  '));
    }

    public function test_tc_ut_acc_008(): void
    {
        $this->assertSame('VCB', $this->normalize(UpdateAccountRequest::class, 'bank_name', '  VCB  '));
    }

    public function test_tc_ut_acc_009(): void
    {
        $this->assertSame('00123', $this->normalize(UpdateAccountRequest::class, 'bank_account_number', '  00123  '));
    }

    public function test_tc_ut_acc_010(): void
    {
        $this->assertSame(123, $this->normalize(UpdateAccountRequest::class, 'account_name', 123));
    }

    public function test_tc_ut_acc_011(): void
    {
        $this->assertSame(123, $this->normalize(UpdateAccountRequest::class, 'bank_name', 123));
    }

    public function test_tc_ut_acc_012(): void
    {
        $this->assertSame(123, $this->normalize(UpdateAccountRequest::class, 'bank_account_number', 123));
    }
}
