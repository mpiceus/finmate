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

        // Controlled comparisons: same total length, different label layouts.
        foreach ([[63,63,57,3],[63,62,58,3],[62,62,59,3],[50,50,50,32,3],[63,63,58,3],[63,62,59,3],[50,50,50,33,3],[50,50,50,34,3],[62,63,58,3],[63,57,63,3],[64,62,57,3],[63,63,3],[63,62,3]] as $sizes) {
            foreach ([false, true] as $distinct) {
                $labels = [];
                foreach ($sizes as $i => $size) {
                    $labels[] = $i === count($sizes)-1 ? 'com' : str_repeat($distinct ? chr(98+$i) : 'b', $size);
                }
                $email = str_repeat('a',64).'@'.implode('.', $labels);
                $v = new EmailValidator;
                $ok = $v->isValid($email, new RFCValidation);
                fwrite(STDERR, 'EMAIL-CONTROL '.json_encode([
                    'length'=>strlen($email), 'labels'=>$sizes, 'distinct'=>$distinct,
                    'rfc'=>$ok, 'laravel'=>Validator::make(['email'=>$email],['email'=>'email'])->passes(),
                    'error'=>$v->getError()?->description(),
                ])."\n");
            }
        }
        $source = (new \ReflectionClass(\Egulias\EmailValidator\Parser\DomainPart::class))->getFileName();
        $lines = file($source);
        foreach ($lines as $i => $line) {
            if (($i >= 150 && $i <= 215) || ($i >= 285 && $i <= 320)) {
                fwrite(STDERR, 'EMAIL-SOURCE '.($i+1).': '.trim($line)."\n");
            }
        }
        $this->assertTrue(Validator::make(['email' => 'user@example.com'], ['email' => 'email'])->passes());
    }

    public function test_local_part_diagnostic(): void
    {
        foreach ([63, 64, 65, 66, 100] as $length) {
            $email = str_repeat('a', $length).'@example.com';
            $v = new EmailValidator;
            $rfc = $v->isValid($email, new RFCValidation);
            $strict = $v->isValid($email, new \\Egulias\\EmailValidator\\Validation\\NoRFCWarningsValidation);
            $v->isValid($email, new RFCValidation);
            fwrite(STDERR, 'LOCAL-DIAG '.json_encode([
                'local'=>$length, 'total'=>strlen($email), 'rfc'=>$rfc, 'strict'=>$strict,
                'laravel'=>Validator::make(['email'=>$email], ['email'=>'email'])->passes(),
                'warnings'=>array_map(fn ($w)=>get_class($w), $v->getWarnings()),
                'error'=>$v->getError()?->description(),
            ]).PHP_EOL);
        }
        foreach ([\\Egulias\\EmailValidator\\Parser\\LocalPart::class, RFCValidation::class, \\Egulias\\EmailValidator\\Validation\\NoRFCWarningsValidation::class] as $class) {
            $lines = file((new \\ReflectionClass($class))->getFileName());
            foreach ($lines as $i=>$line) {
                fwrite(STDERR, 'LOCAL-SOURCE '.$class.' '.($i+1).': '.trim($line).PHP_EOL);
            }
        }
        $this->assertTrue(Validator::make(['email'=>'user@example.com'], ['email'=>'email'])->passes());
    }
}
