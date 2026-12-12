<?php

namespace App\Exceptions;

use RuntimeException;

final class AiScanFailure extends RuntimeException
{
    public function __construct(
        public readonly int $status,
        public readonly string $errorCode,
        string $message,
        public readonly array $errors = [],
        public readonly array $headers = [],
    ) {
        parent::__construct($message);
    }

    public static function invalidUpstream(): self
    {
        return new self(502, 'AI_BAD_RESPONSE', 'The scan service returned an unusable response.');
    }
}
