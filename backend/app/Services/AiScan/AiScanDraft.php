<?php

namespace App\Services\AiScan;

use App\Exceptions\AiScanFailure;
use stdClass;

final class AiScanDraft
{
    private const FIELDS = ['amount', 'currency', 'transaction_date', 'note', 'transaction_type', 'category_key'];

    private const WARNINGS = [
        'AMBIGUOUS_AMOUNT', 'DATE_TIME_REQUIRED', 'AMBIGUOUS_DATE', 'CURRENCY_REVIEW_REQUIRED',
        'CATEGORY_UNRESOLVED', 'TRANSACTION_TYPE_UNCERTAIN', 'OCR_PARTIAL_RESULT', 'AI_CLASSIFICATION_UNAVAILABLE',
    ];

    public static function validate(stdClass $body, string $requestId): array
    {
        $extracted = $body->extracted ?? null;
        $classification = $body->classification ?? null;
        if (($body->request_id ?? null) !== $requestId || ($body->requires_confirmation ?? null) !== true
            || ! $extracted instanceof stdClass || ! $classification instanceof stdClass
            || ! self::hasFields($extracted, ['amount', 'currency', 'transaction_date', 'observed_date', 'note'])
            || ! self::hasFields($classification, ['transaction_type', 'category_key', 'reason_code'])
            || ! self::validList($body->missing_fields ?? null, count(self::FIELDS), self::FIELDS)
            || ! self::validList($body->warnings ?? null, 20)) {
            throw AiScanFailure::invalidUpstream();
        }

        $amount = $extracted->amount;
        $currency = $extracted->currency;
        $timestamp = $extracted->transaction_date;
        $date = $extracted->observed_date;
        $note = $extracted->note;
        $type = $classification->transaction_type;
        $key = $classification->category_key;
        if (($amount !== null && (! self::matches($amount, '/\A(?:0|[1-9][0-9]{0,12})(?:\.[0-9]{1,2})?\z/')
                    || ! preg_match('/[1-9]/', $amount)))
            || ($currency !== null && ! self::matches($currency, '/\A[A-Z]{3}\z/'))
            || ($timestamp !== null && ! self::validUtc($timestamp))
            || ($date !== null && ! self::validDate($date))
            || ($note !== null && (! is_string($note) || mb_strlen($note, 'UTF-8') > 500))
            || ! in_array($type, ['INCOME', 'EXPENSE', 'UNKNOWN', 'TRANSFER'], true)
            || ($key !== null && ! self::matches($key, '/\A[A-Za-z0-9._~-]{1,64}\z/'))
            || ($classification->reason_code !== null && ! self::validCode($classification->reason_code))) {
            throw AiScanFailure::invalidUpstream();
        }

        $warnings = array_values(array_intersect($body->warnings, self::WARNINGS));
        if ($currency !== 'VND') {
            $amount = null;
            $warnings[] = 'CURRENCY_REVIEW_REQUIRED';
        }
        if ($type === 'TRANSFER' || $type === 'UNKNOWN') {
            $type = 'UNKNOWN';
            $warnings[] = 'TRANSACTION_TYPE_UNCERTAIN';
        }
        if ($timestamp === null && $date !== null) {
            $warnings[] = 'DATE_TIME_REQUIRED';
        }
        // Python minimizes note contents. Review strings reintroducing obvious
        // identifiers or multiple OCR lines before displaying them to the client.
        if ($note !== null && (trim($note) === '' || preg_match(
            '/[\p{Cc}\p{Cf}\p{Zl}\p{Zp}]|https?:\/\/|[\w.+-]+@[\w.-]+\.[a-z]{2,}|\d(?:[\s.-]?\d){7,}|(?:số tài khoản|chủ tài khoản|mã giao dịch|mã tham chiếu|số tham chiếu|số thẻ|account number|reference number|cccd|iban)(?![\p{L}\p{N}])|\b(?:ignore previous instructions|system prompt)\b/iu',
            $note,
        ))) {
            $note = null;
            $warnings[] = 'NOTE_REVIEW_REQUIRED';
        }

        return [
            'request_id' => $requestId,
            'extracted' => [
                'amount' => $amount, 'currency' => $currency, 'transaction_date' => $timestamp,
                'observed_date' => $date, 'note' => $note,
            ],
            'transaction_type' => $type,
            'category_key' => $key,
            'warnings' => $warnings,
        ];
    }

    private static function hasFields(stdClass $object, array $fields): bool
    {
        return array_diff($fields, array_keys(get_object_vars($object))) === [];
    }

    private static function validList(mixed $items, int $max, ?array $allowlist = null): bool
    {
        if (! is_array($items) || ! array_is_list($items) || count($items) > $max) {
            return false;
        }
        foreach ($items as $item) {
            if ($allowlist !== null ? ! in_array($item, $allowlist, true) : ! self::validCode($item)) {
                return false;
            }
        }

        return true;
    }

    private static function validCode(mixed $value): bool
    {
        return self::matches($value, '/\A[A-Z][A-Z0-9_]{0,63}\z/');
    }

    private static function validDate(mixed $value): bool
    {
        return self::matches($value, '/\A[0-9]{4}-[0-9]{2}-[0-9]{2}\z/')
            && checkdate((int) substr($value, 5, 2), (int) substr($value, 8, 2), (int) substr($value, 0, 4));
    }

    private static function validUtc(mixed $value): bool
    {
        return self::matches($value, '/\A[0-9]{4}-[0-9]{2}-[0-9]{2}T(?:[01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9](?:\.[0-9]{1,6})?(?:Z|\+00:00)\z/')
            && self::validDate(substr($value, 0, 10));
    }

    private static function matches(mixed $value, string $pattern): bool
    {
        return is_string($value) && preg_match($pattern, $value) === 1;
    }
}
