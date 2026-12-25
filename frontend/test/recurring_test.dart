import 'package:finmate_app/core/network/api_exception.dart';
import 'package:dio/dio.dart';
import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/features/recurring/data/models/recurring_models.dart';
import 'package:finmate_app/features/recurring/data/recurring_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Recurring contracts', () {
    test('TC-IT-REC-771 maps HTTP 422 validation (partial FE)', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
          handler.reject(DioException(requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response(requestOptions: options, statusCode: 422,
              data: <String,dynamic>{'message':'Invalid amount','errors':{'amount':['Must be positive']}})));
        }));
      final repo = ApiRecurringRepository(ApiClient(dio));
      await expectLater(repo.createSchedule({'amount':'0'}),
        throwsA(isA<ValidationApiException>().having((e) => e.errors, 'errors', {'amount':['Must be positive']})));
    });

    test('TC-IT-REC-770 create schedule HTTP contract (partial FE)', () async {
      late RequestOptions request;
      final repo = ApiRecurringRepository(_client((options) {
        request = options;
        return _envelope({'schedule': _schedule()});
      }));
      final payload = <String, dynamic>{
        'name': 'Rent', 'transaction_type': 'EXPENSE',
        'amount': '1000000.00', 'account_id': 1, 'category_id': 2,
        'frequency': 'MONTHLY', 'start_date': '2026-11-30',
      };
      final result = await repo.createSchedule(payload);
      expect(request.method, 'POST');
      expect(request.path, '/recurring-schedules');
      expect(request.data, payload);
      expect((request.data as Map).containsKey('end_date'), isFalse);
      expect(result.id, 3);
      expect(result.endDate, isNull);
    });

    test('TC-IT-REC-772 update amount HTTP contract (partial FE)', () async {
      late RequestOptions request;
      final repo = ApiRecurringRepository(_client((options) {
        request = options;
        return _envelope({'schedule': _schedule()..['amount'] = '900000.00'});
      }));
      final result = await repo.updateSchedule(3, {'amount': '900000.00'});
      expect(request.method, 'PATCH');
      expect(request.path, '/recurring-schedules/3');
      expect(request.data, {'amount': '900000.00'});
      expect(result.amount, '900000.00');
    });

    test('TC-IT-REC-773 clear end date HTTP contract (partial FE)', () async {
      late RequestOptions request;
      final repo = ApiRecurringRepository(_client((options) {
        request = options;
        return _envelope({'schedule': _schedule()});
      }));
      final result = await repo.updateSchedule(3, {'end_date': null});
      expect(request.method, 'PATCH');
      expect(request.path, '/recurring-schedules/3');
      expect(request.data, {'end_date': null});
      expect(result.endDate, isNull);
    });

    test('TC-IT-REC-774 pause HTTP contract (partial FE)', () async {
      late RequestOptions request;
      final repo = ApiRecurringRepository(_client((options) {
        request = options;
        return _envelope({'schedule': _schedule()..['status'] = 'PAUSED'});
      }));
      final result = await repo.pause(3);
      expect(request.method, 'POST');
      expect(request.path, '/recurring-schedules/3/pause');
      expect(result.status, RecurringScheduleStatus.paused);
    });

    test('TC-IT-REC-775 resume HTTP contract (partial FE)', () async {
      late RequestOptions request;
      final repo = ApiRecurringRepository(_client((options) {
        request = options;
        return _envelope({'schedule': _schedule()});
      }));
      final result = await repo.resume(3);
      expect(request.method, 'POST');
      expect(request.path, '/recurring-schedules/3/resume');
      expect(result.status, RecurringScheduleStatus.active);
    });

    test('TC-IT-REC-777 skip HTTP contract (partial FE)', () async {
      late RequestOptions request;
      final repo = ApiRecurringRepository(_client((options) {
        request = options;
        return _envelope({'occurrence': _occurrence()
          ..['status'] = 'SKIPPED'..['display_state'] = 'SKIPPED'});
      }));
      final result = await repo.skip(9);
      expect(request.method, 'POST');
      expect(request.path, '/recurring-occurrences/9/skip');
      expect(result.status, RecurringOccurrenceStatus.skipped);
      expect(result.transaction, isNull);
    });

    test('TC-IT-REC-778 reopen HTTP contract (partial FE)', () async {
      late RequestOptions request;
      final repo = ApiRecurringRepository(_client((options) {
        request = options;
        return _envelope({'occurrence': _occurrence()});
      }));
      final result = await repo.reopen(9);
      expect(request.method, 'POST');
      expect(request.path, '/recurring-occurrences/9/reopen');
      expect(result.status, RecurringOccurrenceStatus.pending);
    });

    test('strictly parses schedule list envelope and pagination', () async {
      final repository = ApiRecurringRepository(
        _client(
          (_) => _envelope({
            'schedules': [_schedule()],
            'pagination': _pagination(),
          }),
        ),
      );
      final page = await repository.schedules();
      expect(page.items.single.status, RecurringScheduleStatus.active);
      expect(page.pagination.hasMore, isTrue);
    });

    test('rejects malformed successful schedule envelope', () async {
      final repository = ApiRecurringRepository(
        _client((_) => _envelope({'schedule_id': 1})),
      );
      await expectLater(repository.schedule(1), throwsFormatException);
    });

    test('parses occurrence snapshot and linked transaction', () {
      final value = RecurringOccurrence.fromJson(_occurrence());
      expect(value.id, 9);
      expect(value.scheduleId, 3);
      expect(value.status, RecurringOccurrenceStatus.pending);
      expect(value.displayState, 'DUE');
      expect(value.transaction, isNull);
      expect(value.amount, '1000000.00');
    });

    test('unknown schedule and occurrence enums fail closed', () {
      expect(
        () => RecurringSchedule.fromJson(_schedule()..['status'] = 'DELETED'),
        throwsFormatException,
      );
      expect(
        () =>
            RecurringOccurrence.fromJson(_occurrence()..['status'] = 'UNKNOWN'),
        throwsFormatException,
      );
    });

    test(
      'confirmation sends only supported overrides and unwraps both records',
      () async {
        late RequestOptions request;
        final repository = ApiRecurringRepository(
          _client((options) {
            request = options;
            return _envelope({
              'occurrence': _occurrence()
                ..['status'] = 'CONFIRMED'
                ..['display_state'] = 'CONFIRMED'
                ..['transaction'] = _transaction(),
              'transaction': _transaction(),
            });
          }),
        );
        final result = await repository.confirm(9, {
          'amount': '900000.00',
          'note': 'Paid',
        });
        expect(result.transaction.id, 77);
        expect(result.occurrence.status, RecurringOccurrenceStatus.confirmed);
        expect(result.occurrence.transaction?.id, 77);
        expect(request.method, 'POST');
        expect(request.path, '/recurring-occurrences/9/confirmation');
        expect(request.data, {'amount': '900000.00', 'note': 'Paid'});
      },
    );

    test(
      'forecast distinguishes actual, materialized and virtual events',
      () async {
        final repository = ApiRecurringRepository(
          _client(
            (_) => _envelope({
              'timezone': 'Asia/Ho_Chi_Minh',
              'from': '2026-11-29',
              'through': '2026-12-29',
              'accounts': [
                {
                  'account_id': 1,
                  'current_balance': '10000000.00',
                  'projected_balance': '-1.00',
                },
              ],
              'events': [
                {
                  'kind': 'ACTUAL',
                  'date': '2026-12-01',
                  'type': 'TRANSFER',
                  'amount': '1.00',
                  'account_id': 1,
                  'transaction_id': 7,
                  'occurrence_id': null,
                  'schedule_id': null,
                  'name': null,
                  'projected_balance': '9999999.00',
                },
                {
                  'kind': 'PROJECTED',
                  'date': '2026-12-02',
                  'type': 'EXPENSE',
                  'amount': '2.00',
                  'account_id': 1,
                  'transaction_id': null,
                  'occurrence_id': 9,
                  'schedule_id': 3,
                  'name': 'Rent',
                  'materialized': true,
                  'projected_balance': '9999997.00',
                },
                {
                  'kind': 'PROJECTED',
                  'date': '2026-12-03',
                  'type': 'INCOME',
                  'amount': '3.00',
                  'account_id': 1,
                  'transaction_id': null,
                  'occurrence_id': null,
                  'schedule_id': 4,
                  'name': 'Salary',
                  'materialized': false,
                  'projected_balance': '10000000.00',
                },
              ],
              'warnings': [
                {
                  'account_id': 1,
                  'occurrence_id': 9,
                  'schedule_id': 3,
                  'expected_date': '2026-12-02',
                  'schedule_name': 'Rent',
                  'projected_balance': '-1.00',
                  'deficit_amount': '1.00',
                },
              ],
            }),
          ),
        );
        final value = await repository.forecast();
        expect(value.events[0].kind, 'ACTUAL');
        expect(value.events[0].type, ForecastEventType.transfer);
        expect(value.events[1].materialized, isTrue);
        expect(value.events[2].isVirtual, isTrue);
        expect(value.warnings.single.deficitAmount, '1.00');
        expect(value.warnings.single.accountId, 1);
        expect(value.warnings.single.expectedDate, DateTime(2026, 12, 2));
        expect(value.accounts.single.projectedBalance, '-1.00');
      },
    );

    test(
      'large exact money and month-end dates remain strings/calendar dates',
      () {
        final value = RecurringSchedule.fromJson(
          _schedule()
            ..['amount'] = '9999999999999.99'
            ..['start_date'] = '2028-02-29'
            ..['next_occurrence'] = '2028-03-31',
        );
        expect(value.amount, '9999999999999.99');
        expect(value.startDate, DateTime(2028, 2, 29));
        expect(value.nextOccurrence, DateTime(2028, 3, 31));
      },
    );
  });
}

ApiClient _client(Map<String, dynamic> Function(RequestOptions) data) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) => handler.resolve(
          Response(
            requestOptions: options,
            statusCode: options.method == 'POST' ? 201 : 200,
            data: data(options),
          ),
        ),
      ),
    );
  return ApiClient(dio);
}

Map<String, dynamic> _envelope(Map<String, dynamic> data) => {
  'success': true,
  'data': data,
  'message': 'ok',
};
Map<String, dynamic> _pagination() => {
  'current_page': 1,
  'per_page': 15,
  'total': 16,
  'last_page': 2,
};
Map<String, dynamic> _schedule() => {
  'schedule_id': 3,
  'account_id': 1,
  'category_id': 2,
  'name': 'Rent',
  'transaction_type': 'EXPENSE',
  'amount': '1000000.00',
  'frequency': 'MONTHLY',
  'start_date': '2026-11-30',
  'end_date': null,
  'next_occurrence': '2026-12-30',
  'status': 'ACTIVE',
  'revision': 1,
};
Map<String, dynamic> _occurrence() => {
  'occurrence_id': 9,
  'schedule_id': 3,
  'occurrence_date': '2026-11-29',
  'status': 'PENDING',
  'display_state': 'DUE',
  'name': 'Rent',
  'transaction_type': 'EXPENSE',
  'amount': '1000000.00',
  'account_id': 1,
  'category_id': 2,
  'schedule_revision': 1,
  'transaction': null,
  'created_at': '2026-11-01T00:00:00Z',
  'updated_at': '2026-11-01T00:00:00Z',
};
Map<String, dynamic> _transaction() => {
  'transaction_id': 77,
  'account_id': 1,
  'category_id': 2,
  'transaction_type': 'EXPENSE',
  'amount': '1000000.00',
  'transaction_date': '2026-11-29T00:00:00.000000Z',
  'note': null,
  'location': null,
  'image': null,
  'destination_account_id': null,
  'status': 'COMPLETED',
};
