import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import 'models/scan_draft.dart';

abstract interface class ScanRepository {
  Future<ScanDraft> scan(
    Uint8List image,
    String filename,
    CancelToken cancelToken,
  );
}

final scanRepositoryProvider = Provider<ScanRepository>(
  (ref) => ApiScanRepository(ref.watch(apiClientProvider)),
);

class ApiScanRepository implements ScanRepository {
  const ApiScanRepository(this._client);
  final ApiClient _client;
  static const timeout = Duration(seconds: 95);

  @override
  Future<ScanDraft> scan(
    Uint8List image,
    String filename,
    CancelToken cancelToken,
  ) async {
    final mime = image.length >= 3 && image[0] == 0xff && image[1] == 0xd8
        ? 'image/jpeg'
        : 'image/png';
    final data = FormData.fromMap({
      'image': MultipartFile.fromBytes(
        image,
        filename: filename,
        contentType: DioMediaType.parse(mime),
      ),
    });
    final envelope = await _client.postMultipart(
      '/transactions/scan',
      data: data,
      cancelToken: cancelToken,
      timeout: timeout,
    );
    final draft = ScanDraft.fromEnvelope(envelope);
    if (kDebugMode) {
      debugPrint(
        'CP6 scan response: type=${draft.type.name}, '
        'amount=${draft.amount != null}, note=${draft.note != null}, '
        'date=${draft.transactionDate != null}, '
        'observedDate=${draft.observedDate != null}, '
        'categoryId=${draft.categoryId}, '
        'missing=${draft.missingFields.join(",")}, '
        'warnings=${draft.warnings.join(",")}',
      );
    }
    return draft;
  }
}
