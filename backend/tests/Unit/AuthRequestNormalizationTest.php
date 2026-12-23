<?php

namespace Tests\Unit;

use App\Http\Requests\Auth\RegisterRequest;
use App\Http\Requests\Auth\LoginRequest;
use App\Http\Requests\User\UpdateProfileRequest;
use PHPUnit\Framework\TestCase;
use ReflectionMethod;

class AuthRequestNormalizationTest extends TestCase
{
    private function normalize(string $class, array $input): object
    {
        $request = $class::create('/', 'POST', $input);
        (new ReflectionMethod($class, 'prepareForValidation'))->invoke($request);

        return $request;
    }

    public function test_tc_ut_aut_009(): void
    {
        $this->assertSame('user@example.com', $this->normalize(RegisterRequest::class, ['email' => ' USER@Example.com '])->input('email'));
    }

    public function test_tc_ut_aut_010(): void
    {
        $this->assertSame('Nguyen Van A', $this->normalize(RegisterRequest::class, ['full_name' => ' Nguyen Van A '])->input('full_name'));
    }

    public function test_tc_ut_aut_011(): void
    {
        $this->assertSame('user@example.com', $this->normalize(LoginRequest::class, ['email' => ' USER@Example.com '])->input('email'));
    }

    public function test_tc_ut_aut_012(): void
    {
        $this->assertSame(123, $this->normalize(UpdateProfileRequest::class, ['full_name' => 123])->input('full_name'));
    }
}
