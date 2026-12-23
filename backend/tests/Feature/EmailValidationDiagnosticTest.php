<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\Validator;
use Egulias\EmailValidator\EmailValidator;
use Egulias\EmailValidator\Validation\RFCValidation;
use Tests\TestCase;

class EmailValidationDiagnosticTest extends TestCase
{
    public function test_email_validation_diagnostic(): void
    {
        foreach ([1, 32, 63, 64] as $localLength) {
            foreach ([100, 120, 127, 128, 129, 130, 150, 180, 200, 250, 252, 253, 254, 255, 256] as $length) {
                $remaining = $length - $localLength - 1 - 4;
                $labels = [];
                while ($remaining > 63) {
                    $labels[] = str_repeat('b', 63);
                    $remaining -= 64;
                }
                $labels[] = str_repeat('d', $remaining);
                $email = str_repeat('a', $localLength).'@'.implode('.', $labels).'.com';
                $validator = new EmailValidator;
                $valid = $validator->isValid($email, new RFCValidation);
                $error = $validator->getError();
                fwrite(STDERR, 'EMAIL-DIAG '.json_encode([
                    'length' => strlen($email),
                    'local' => $localLength,
                    'domain' => strlen(explode('@', $email)[1]),
                    'labels' => array_map('strlen', explode('.', explode('@', $email)[1])),
                    'rfc' => $valid,
                    'laravel_email' => Validator::make(['email' => $email], ['email' => 'email'])->passes(),
                    'max255' => Validator::make(['email' => $email], ['email' => 'max:255'])->passes(),
                    'error' => $error ? get_class($error) : null,
                    'description' => $error ? $error->description() : null,
                    'code' => $error ? $error->code() : null,
                    'warnings' => array_map(fn ($w) => get_class($w), $validator->getWarnings()),
                ])."\n");
            }
        }
        $this->assertTrue(Validator::make(['email' => 'user@example.com'], ['email' => 'email'])->passes());
    }
}
