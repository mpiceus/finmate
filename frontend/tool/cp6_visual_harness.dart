// Local CP6 visual verification entrypoint. Run with a mock scan repository;
// this file never reads credentials or calls a server.
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:finmate_app/core/network/api_exception.dart';
import 'package:finmate_app/core/theme/finmate_theme.dart';
import 'package:finmate_app/features/accounts/data/models/account.dart';
import 'package:finmate_app/features/categories/data/models/category.dart';
import 'package:finmate_app/features/transactions/data/models/scan_draft.dart';
import 'package:finmate_app/features/transactions/data/scan_image.dart';
import 'package:finmate_app/features/transactions/data/scan_repository.dart';
import 'package:finmate_app/features/transactions/presentation/providers/transactions_controller.dart';
import 'package:finmate_app/features/transactions/presentation/screens/transaction_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

const scenario = String.fromEnvironment(
  'CP6_SCENARIO',
  defaultValue: 'success',
);

void main() {
  final image = img.Image(width: 240, height: 280);
  img.fill(image, color: img.ColorRgb8(252, 252, 249));
  for (var y = 35; y < 245; y += 25) {
    img.drawLine(
      image,
      x1: 28,
      y1: y,
      x2: 200,
      y2: y,
      color: img.ColorRgb8(160, 190, 200),
      thickness: 2,
    );
  }
  final scanImage = ScanImageProcessor.process(
    Uint8List.fromList(img.encodePng(image)),
  );
  runApp(
    ProviderScope(
      overrides: [
        transactionLookupsProvider.overrideWith(
          (_) async => const TransactionLookups(
            accounts: {
              1: Account(
                id: 1,
                name: 'Ví thử nghiệm',
                type: AccountType.cash,
                initialBalance: '0.00',
                currentBalance: '0.00',
                status: AccountStatus.active,
              ),
            },
            categories: {
              3: Category(
                id: 3,
                name: 'Ăn uống',
                type: CategoryType.expense,
                status: CategoryStatus.active,
                isAvailableForTransactions: true,
              ),
            },
          ),
        ),
        scanRepositoryProvider.overrideWithValue(const _VisualScanRepository()),
      ],
      child: MaterialApp(
        theme: FinMateTheme.light(),
        home: TransactionFormScreen(
          initialScanImage: scenario == 'empty' ? null : scanImage,
        ),
      ),
    ),
  );
}

class _VisualScanRepository implements ScanRepository {
  const _VisualScanRepository();
  @override
  Future<ScanDraft> scan(
    Uint8List image,
    String filename,
    CancelToken cancelToken,
  ) async {
    await Future<void>.delayed(const Duration(seconds: 7));
    if (scenario == 'failure') throw const ScanApiException(statusCode: 503);
    final partial = scenario == 'partial';
    final unknown = scenario == 'unknown';
    return ScanDraft.fromEnvelope({
      'success': true,
      'data': {
        'request_id': 'mock-only',
        'extracted': {
          'amount': partial ? null : '174540.00',
          'currency': 'VND',
          'transaction_date': partial ? null : '2026-10-04T10:12:58Z',
          'observed_date': '2026-10-04',
          'note': partial ? null : 'Bữa trưa thử nghiệm',
        },
        'classification': {
          'transaction_type': unknown ? 'UNKNOWN' : 'EXPENSE',
          'category_id': partial || unknown ? null : 3,
        },
        'missing_fields': partial ? ['amount', 'category_id'] : <String>[],
        'warnings': partial ? ['PARTIAL_EXTRACTION'] : <String>[],
        'requires_confirmation': true,
      },
    });
  }
}
