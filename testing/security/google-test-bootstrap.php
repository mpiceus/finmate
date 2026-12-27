<?php
namespace Google {
    final class Client {
        public static array $responses = [];
        public function __construct(array $config = []) {}
        public function verifyIdToken($token) {
            if (!self::$responses) throw new \LogicException('Unexpected SDK invocation');
            return array_shift(self::$responses);
        }
    }
}
namespace {
    // Composer is loaded by PHPUnit after this prepend file.
}
