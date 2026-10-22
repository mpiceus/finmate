<?php

namespace App\Services;

use App\Contracts\GoogleIdTokenVerifier;
use App\Data\GoogleIdentity;
use App\Exceptions\InvalidGoogleToken;
use Google\Client;
use Throwable;

final class GoogleTokenVerifier implements GoogleIdTokenVerifier
{
    public function verify(string $idToken): GoogleIdentity
    {
        $clientId = (string) config('services.google.client_id');
        if ($clientId === '') {
            throw new InvalidGoogleToken('Google authentication is not configured.');
        }

        try {
            $payload = (new Client(['client_id' => $clientId]))->verifyIdToken($idToken);
        } catch (Throwable $exception) {
            report($exception);
            throw new InvalidGoogleToken('Invalid Google ID token.', previous: $exception);
        }

        if (! is_array($payload)) {
            throw new InvalidGoogleToken('Invalid Google ID token.');
        }

        $issuer = $payload['iss'] ?? null;
        $email = filter_var($payload['email'] ?? null, FILTER_VALIDATE_EMAIL);
        if (! is_string($payload['sub'] ?? null)
            || $payload['sub'] === ''
            || ($payload['aud'] ?? null) !== $clientId
            || ! in_array($issuer, ['accounts.google.com', 'https://accounts.google.com'], true)
            || ! is_numeric($payload['exp'] ?? null)
            || (int) $payload['exp'] <= time()
            || ! in_array($payload['email_verified'] ?? false, [true, 'true', 1, '1'], true)
            || $email === false) {
            throw new InvalidGoogleToken('Invalid Google ID token.');
        }

        $name = trim((string) ($payload['name'] ?? ''));
        if ($name === '') {
            $name = strstr($email, '@', true) ?: 'Google User';
        }

        return new GoogleIdentity($payload['sub'], strtolower($email), mb_substr($name, 0, 100));
    }
}
