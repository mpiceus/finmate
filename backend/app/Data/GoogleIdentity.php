<?php

namespace App\Data;

final readonly class GoogleIdentity
{
    public function __construct(
        public string $subject,
        public string $email,
        public string $fullName,
    ) {}
}
