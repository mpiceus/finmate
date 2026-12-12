<?php

namespace App\Services\AiScan;

use App\Exceptions\AiScanFailure;
use Illuminate\Http\Request;
use Illuminate\Http\UploadedFile;

final class ScanImage
{
    private const MAX_BYTES = 1_000_000;

    private const MAX_PIXELS = 12_000_000;

    /** @return array{0: UploadedFile, 1: string} */
    public static function fromRequest(Request $request): array
    {
        if (! preg_match('~^multipart/form-data\s*;~i', $request->header('Content-Type', ''))) {
            throw new AiScanFailure(415, 'UNSUPPORTED_MEDIA_TYPE', 'Use multipart/form-data with one image.');
        }

        $file = $request->file('image');
        if ($request->request->all() !== [] || $request->query->all() !== []
            || array_keys($request->allFiles()) !== ['image'] || ! $file instanceof UploadedFile) {
            self::invalid('Supply exactly one image file.');
        }

        if (in_array($file->getError(), [UPLOAD_ERR_INI_SIZE, UPLOAD_ERR_FORM_SIZE], true)) {
            self::tooLarge();
        }
        if (! $file->isValid()) {
            self::invalid('The image upload is incomplete.');
        }

        // Read only metadata here. Python performs full decoding and validates a single frame.
        $path = $file->getPathname();
        $size = @filesize($path);
        if ($size === false || $size === 0) {
            self::invalid('The image is empty or unreadable.');
        }
        if ($size > self::MAX_BYTES) {
            self::tooLarge();
        }

        $mime = (new \finfo(FILEINFO_MIME_TYPE))->file($path);
        if (! in_array($mime, ['image/jpeg', 'image/png'], true)) {
            throw new AiScanFailure(415, 'UNSUPPORTED_IMAGE_TYPE', 'Only JPEG and PNG images are supported.');
        }
        $image = @getimagesize($path);
        if ($image === false || $image['mime'] !== $mime || $image[0] < 1 || $image[1] < 1) {
            self::invalid('The image header is invalid.');
        }
        if ($image[0] > intdiv(self::MAX_PIXELS, $image[1])) {
            self::tooLarge();
        }

        return [$file, $mime];
    }

    private static function invalid(string $reason): never
    {
        throw new AiScanFailure(422, 'VALIDATION_ERROR', 'The given data was invalid.', ['image' => [$reason]]);
    }

    private static function tooLarge(): never
    {
        throw new AiScanFailure(413, 'IMAGE_TOO_LARGE', 'The image exceeds the upload limit.');
    }
}
