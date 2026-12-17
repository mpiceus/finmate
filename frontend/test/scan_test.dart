import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/core/network/api_exception.dart';
import 'package:finmate_app/features/categories/data/models/category.dart';
import 'package:finmate_app/features/categories/presentation/widgets/category_widgets.dart';
import 'package:finmate_app/features/transactions/data/models/scan_draft.dart';
import 'package:finmate_app/features/transactions/data/scan_image.dart';
import 'package:finmate_app/features/transactions/data/scan_repository.dart';
import 'package:finmate_app/features/transactions/presentation/providers/transactions_controller.dart';
import 'package:finmate_app/features/transactions/presentation/screens/transaction_form_screen.dart';
import 'package:finmate_app/core/theme/finmate_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

void main() {
  test(
    'scan uploads only image with per-request timeout and existing interceptor',
    () async {
      RequestOptions? observed;
      final dio =
          Dio(
              BaseOptions(
                baseUrl: 'https://example.test',
                receiveTimeout: const Duration(seconds: 30),
              ),
            )
            ..interceptors.add(
              InterceptorsWrapper(
                onRequest: (options, handler) {
                  options.headers['Authorization'] = 'Bearer synthetic-token';
                  observed = options;
                  handler.resolve(
                    Response(
                      requestOptions: options,
                      statusCode: 200,
                      data: _response(),
                    ),
                  );
                },
              ),
            );
      final repository = ApiScanRepository(ApiClient(dio));
      final image = Uint8List.fromList(
        img.encodePng(img.Image(width: 4, height: 4)),
      );
      final result = await repository.scan(image, 'receipt.png', CancelToken());
      expect(result.amount, '9999999999999.99');
      expect(observed!.path, '/transactions/scan');
      expect(observed!.headers['Authorization'], 'Bearer synthetic-token');
      expect(observed!.receiveTimeout, const Duration(seconds: 95));
      expect(dio.options.receiveTimeout, const Duration(seconds: 30));
      final form = observed!.data as FormData;
      expect(form.fields, isEmpty);
      expect(form.files.map((entry) => entry.key), ['image']);
    },
  );

  test(
    'partial and UNKNOWN draft retain null fields and date-only observation',
    () {
      final data = _response();
      final draft = Map<String, dynamic>.from(data['data'] as Map);
      draft['extracted'] = {
        'amount': null,
        'transaction_date': null,
        'observed_date': '2026-10-04',
        'note': null,
      };
      draft['classification'] = {
        'transaction_type': 'UNKNOWN',
        'category_id': null,
      };
      data['data'] = draft;
      final result = ScanDraft.fromEnvelope(data);
      expect(result.amount, isNull);
      expect(result.transactionDate, isNull);
      expect(result.observedDate, '2026-10-04');
      expect(result.type, ScanTransactionType.unknown);
      expect(result.categoryId, isNull);
    },
  );

  test('UTC timestamp converts to local instant and malformed envelope is rejected', () {
    final result = ScanDraft.fromEnvelope(_response());
    expect(
      result.transactionDate!.toUtc(),
      DateTime.utc(2026, 10, 4, 10, 12, 58),
    );
    expect(
      () => ScanDraft.fromEnvelope({'success': false, 'data': {}}),
      throwsFormatException,
    );
    final invalid = _response();
    (invalid['data'] as Map)['requires_confirmation'] = false;
    expect(() => ScanDraft.fromEnvelope(invalid), throwsFormatException);
  });

  test('image processor checks signature, pixels and output bytes', () {
    expect(
      () => ScanImageProcessor.process(Uint8List.fromList([1, 2, 3])),
      throwsA(isA<ScanImageException>()),
    );
    final noisy = img.Image(width: 1200, height: 1200);
    final random = Random(42);
    for (var y = 0; y < noisy.height; y++) {
      for (var x = 0; x < noisy.width; x++) {
        noisy.setPixelRgb(
          x,
          y,
          random.nextInt(256),
          random.nextInt(256),
          random.nextInt(256),
        );
      }
    }
    final raw = Uint8List.fromList(img.encodeJpg(noisy, quality: 100));
    expect(raw.length, greaterThan(1000000));
    final processed = ScanImageProcessor.process(raw);
    expect(processed.bytes.length, lessThanOrEqualTo(1000000));
    expect(processed.bytes.length, lessThan(raw.length));
    expect(processed.width * processed.height, lessThanOrEqualTo(12000000));
    expect(processed.width / processed.height, closeTo(1, .001));
  });

  test(
    'category icon registry uses semantic key and deterministic fallback',
    () {
      Category category(String name, {String? icon}) => Category(
        id: 123,
        name: name,
        type: CategoryType.expense,
        status: CategoryStatus.active,
        isAvailableForTransactions: true,
        icon: icon,
      );
      expect(
        CategoryIconResolver.materialFor(category('Ăn uống')),
        Icons.restaurant,
      );
      expect(
        CategoryIconResolver.materialFor(category('Custom', icon: 'transport')),
        Icons.directions_car,
      );
      expect(
        CategoryIconResolver.materialFor(category('Unmapped')),
        Icons.sell_outlined,
      );
    },
  );
  test('scan maps gateway statuses without exposing server body', () async {
    for (final status in [502, 503, 504]) {
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  response: Response(
                    requestOptions: options,
                    statusCode: status,
                    data: {'message': 'private upstream error'},
                  ),
                  type: DioExceptionType.badResponse,
                ),
              );
            },
          ),
        );
      final client = ApiClient(dio);
      await expectLater(
        client.postMultipart(
          '/transactions/scan',
          data: FormData.fromMap({}),
          cancelToken: CancelToken(),
          timeout: const Duration(seconds: 95),
        ),
        throwsA(
          isA<ScanApiException>().having((e) => e.statusCode, 'status', status),
        ),
      );
    }
  });

  test('scan maps client statuses and timeout', () async {
    for (final (status, expected) in [
      (401, UnauthorizedApiException),
      (413, ClientApiException),
      (415, ClientApiException),
      (422, ValidationApiException),
      (429, RateLimitApiException),
    ]) {
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  response: Response(
                    requestOptions: options,
                    statusCode: status,
                  ),
                  type: DioExceptionType.badResponse,
                ),
              );
            },
          ),
        );
      try {
        await ApiClient(dio).postMultipart(
          '/transactions/scan',
          data: FormData.fromMap({}),
          cancelToken: CancelToken(),
          timeout: const Duration(seconds: 95),
        );
        fail('Expected HTTP $status to fail');
      } catch (error) {
        expect(error.runtimeType, expected);
      }
    }
    final timeoutDio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.receiveTimeout,
              ),
            );
          },
        ),
      );
    await expectLater(
      ApiClient(timeoutDio).postMultipart(
        '/transactions/scan',
        data: FormData.fromMap({}),
        cancelToken: CancelToken(),
        timeout: const Duration(seconds: 95),
      ),
      throwsA(
        isA<ScanApiException>().having((e) => e.timeout, 'timeout', true),
      ),
    );
  });

  testWidgets(
    'camera/gallery choice shows preview; removal suppresses stale scan',
    (tester) async {
      final raw = Uint8List.fromList(
        img.encodePng(img.Image(width: 8, height: 8)),
      );
      final fake = _FakeScanRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            scanRepositoryProvider.overrideWithValue(fake),
            transactionLookupsProvider.overrideWith(
              (_) async =>
                  const TransactionLookups(accounts: {}, categories: {}),
            ),
          ],
          child: MaterialApp(
            theme: FinMateTheme.light(),
            home: TransactionFormScreen(imagePicker: _FakeImagePicker(raw)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final sparkle = find.byKey(const Key('scan-sparkle'));
      await tester.scrollUntilVisible(
        sparkle,
        250,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('transaction-form-scroll')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(tester.widget<IconButton>(sparkle).onPressed, isNull);
      await tester.tap(find.byKey(const Key('scan-camera')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chọn từ thư viện'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('scan-preview')), findsOneWidget);
      expect(tester.widget<IconButton>(sparkle).onPressed, isNotNull);
      await tester.tap(sparkle);
      await tester.pump();
      expect(fake.calls, 1);
      expect(tester.widget<IconButton>(sparkle).onPressed, isNull);
      await tester.tap(find.byKey(const Key('scan-remove')));
      await tester.pump();
      fake.complete(ScanDraft.fromEnvelope(_response()));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('scan-preview')), findsNothing);
      expect(tester.widget<IconButton>(sparkle).onPressed, isNull);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(TransactionFormScreen)),
      );
      expect(container.read(transactionMutationProvider).draft.amount, isEmpty);
    },
  );

  testWidgets(
    'scan fills available values without replacing edits made while pending',
    (tester) async {
      final raw = Uint8List.fromList(
        img.encodePng(img.Image(width: 8, height: 8)),
      );
      final fake = _FakeScanRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            scanRepositoryProvider.overrideWithValue(fake),
            transactionLookupsProvider.overrideWith(
              (_) async => const TransactionLookups(
                accounts: {},
                categories: {
                  12: Category(
                    id: 12,
                    name: 'Food',
                    type: CategoryType.expense,
                    status: CategoryStatus.active,
                    isAvailableForTransactions: true,
                  ),
                },
              ),
            ),
          ],
          child: MaterialApp(
            theme: FinMateTheme.light(),
            home: TransactionFormScreen(
              initialScanImage: ScanImageProcessor.process(raw),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final sparkle = find.byKey(const Key('scan-sparkle'));
      await tester.scrollUntilVisible(
        sparkle,
        250,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('transaction-form-scroll')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(sparkle);
      await tester.pump();
      await tester.enterText(
        find.byKey(const Key('transaction-note')),
        'User edit',
      );
      fake.complete(ScanDraft.fromEnvelope(_response()));
      await tester.pumpAndSettle();
      final draft = ProviderScope.containerOf(
        tester.element(find.byType(TransactionFormScreen)),
      ).read(transactionMutationProvider).draft;
      expect(draft.note, 'User edit');
      expect(draft.amount, '9999999999999.99');
      expect(draft.categoryId, 12);
      expect(draft.accountId, isNull);
    },
  );

  testWidgets('Android lost picker data restores preview without scanning', (
    tester,
  ) async {
    final raw = Uint8List.fromList(
      img.encodePng(img.Image(width: 8, height: 8)),
    );
    final fake = _FakeScanRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          scanRepositoryProvider.overrideWithValue(fake),
          transactionLookupsProvider.overrideWith(
            (_) async => const TransactionLookups(accounts: {}, categories: {}),
          ),
        ],
        child: MaterialApp(
          theme: FinMateTheme.light(),
          home: TransactionFormScreen(
            imagePicker: _FakeImagePicker(raw, recover: true),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('scan-preview')),
      250,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('transaction-form-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.byKey(const Key('scan-preview')), findsOneWidget);
    expect(fake.calls, 0);
  });
}

class _FakeImagePicker extends ImagePicker {
  _FakeImagePicker(this.bytes, {this.recover = false});
  final Uint8List bytes;
  final bool recover;
  @override
  Future<LostDataResponse> retrieveLostData() async => recover
      ? LostDataResponse(
          files: [
            XFile.fromData(bytes, name: 'recovered.png', mimeType: 'image/png'),
          ],
        )
      : LostDataResponse.empty();
  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async =>
      XFile.fromData(bytes, name: 'synthetic.png', mimeType: 'image/png');
}

class _FakeScanRepository implements ScanRepository {
  final _pending = Completer<ScanDraft>();
  int calls = 0;
  @override
  Future<ScanDraft> scan(
    Uint8List image,
    String filename,
    CancelToken cancelToken,
  ) {
    calls++;
    return _pending.future;
  }

  void complete(ScanDraft value) => _pending.complete(value);
}

Map<String, dynamic> _response() => {
  'success': true,
  'message': 'Draft extracted.',
  'data': {
    'request_id': 'synthetic',
    'extracted': {
      'amount': '9999999999999.99',
      'currency': 'VND',
      'transaction_date': '2026-10-04T10:12:58Z',
      'observed_date': '2026-10-04',
      'note': 'Synthetic',
    },
    'classification': {'transaction_type': 'EXPENSE', 'category_id': 12},
    'missing_fields': <String>[],
    'warnings': <String>[],
    'requires_confirmation': true,
  },
};
