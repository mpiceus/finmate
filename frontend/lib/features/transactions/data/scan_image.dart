import 'dart:typed_data';

import 'package:image/image.dart' as img;

class ScanImage {
  const ScanImage(this.bytes, this.filename, this.width, this.height);
  final Uint8List bytes;
  final String filename;
  final int width;
  final int height;
}

class ScanImageException implements Exception {
  const ScanImageException();
}

abstract final class ScanImageProcessor {
  static const maxBytes = 1000000;
  static const maxPixels = 12000000;

  static ScanImage process(Uint8List source) {
    try {
      final jpeg =
          source.length >= 3 &&
          source[0] == 0xff &&
          source[1] == 0xd8 &&
          source[2] == 0xff;
      final png =
          source.length >= 8 &&
          source[0] == 0x89 &&
          source[1] == 0x50 &&
          source[2] == 0x4e &&
          source[3] == 0x47 &&
          source[4] == 0x0d &&
          source[5] == 0x0a &&
          source[6] == 0x1a &&
          source[7] == 0x0a;
      if (!jpeg && !png) throw const ScanImageException();
      final original = img.decodeImage(source);
      if (original == null || original.width < 1 || original.height < 1) {
        throw const ScanImageException();
      }
      img.Image decoded = original;
      if (source.length <= maxBytes &&
          decoded.width * decoded.height <= maxPixels) {
        return ScanImage(
          source,
          jpeg ? 'receipt.jpg' : 'receipt.png',
          decoded.width,
          decoded.height,
        );
      }
      decoded = img.bakeOrientation(decoded);
      // Preserve aspect ratio and keep transparent PNGs in PNG format.
      for (final longest in [1800, 1400, 1100, 850, 650]) {
        final currentLongest = decoded.width > decoded.height
            ? decoded.width
            : decoded.height;
        if (currentLongest > longest ||
            decoded.width * decoded.height > maxPixels) {
          decoded = decoded.width >= decoded.height
              ? img.copyResize(decoded, width: longest)
              : img.copyResize(decoded, height: longest);
        }
        final encoded = png
            ? img.encodePng(decoded)
            : img.encodeJpg(decoded, quality: 82);
        if (encoded.length <= maxBytes &&
            decoded.width * decoded.height <= maxPixels) {
          // Re-decode to ensure a valid upload after processing.
          final checked = img.decodeImage(Uint8List.fromList(encoded));
          if (checked == null ||
              checked.width != decoded.width ||
              checked.height != decoded.height) {
            throw const ScanImageException();
          }
          return ScanImage(
            Uint8List.fromList(encoded),
            jpeg ? 'receipt.jpg' : 'receipt.png',
            checked.width,
            checked.height,
          );
        }
      }
      throw const ScanImageException();
    } catch (_) {
      throw const ScanImageException();
    }
  }
}
