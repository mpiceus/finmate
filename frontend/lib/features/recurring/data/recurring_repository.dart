import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../transactions/data/models/transaction.dart';
import 'models/recurring_models.dart';

abstract interface class RecurringRepository {
  Future<RecurringPage<RecurringSchedule>> schedules({
    int page = 1,
    String? status,
  });
  Future<RecurringSchedule> schedule(int id);
  Future<RecurringSchedule> createSchedule(Map<String, dynamic> payload);
  Future<RecurringSchedule> updateSchedule(
    int id,
    Map<String, dynamic> payload,
  );
  Future<RecurringSchedule> pause(int id);
  Future<RecurringSchedule> resume(int id);
  Future<RecurringPage<RecurringOccurrence>> occurrences({
    int page = 1,
    String? state,
    int? scheduleId,
  });
  Future<RecurringOccurrence> occurrence(int id);
  Future<RecurringConfirmationResult> confirm(
    int id,
    Map<String, dynamic> payload,
  );
  Future<RecurringOccurrence> skip(int id);
  Future<RecurringOccurrence> reopen(int id);
  Future<RecurringForecast> forecast({int? accountId});
}

final recurringRepositoryProvider = Provider<RecurringRepository>(
  (ref) => ApiRecurringRepository(ref.watch(apiClientProvider)),
);

class ApiRecurringRepository implements RecurringRepository {
  const ApiRecurringRepository(this._client);
  final ApiClient _client;

  @override
  Future<RecurringPage<RecurringSchedule>> schedules({
    int page = 1,
    String? status,
  }) async {
    final data = _data(
      await _client.get(
        '/recurring-schedules',
        query: {'page': page, 'per_page': 15, 'status': ?status},
      ),
    );
    return _page(data, 'schedules', RecurringSchedule.fromJson);
  }

  @override
  Future<RecurringSchedule> schedule(int id) async =>
      _schedule(await _client.get('/recurring-schedules/$id'));
  @override
  Future<RecurringSchedule> createSchedule(
    Map<String, dynamic> payload,
  ) async =>
      _schedule(await _client.post('/recurring-schedules', data: payload));
  @override
  Future<RecurringSchedule> updateSchedule(
    int id,
    Map<String, dynamic> payload,
  ) async =>
      _schedule(await _client.patch('/recurring-schedules/$id', data: payload));
  @override
  Future<RecurringSchedule> pause(int id) async =>
      _schedule(await _client.post('/recurring-schedules/$id/pause'));
  @override
  Future<RecurringSchedule> resume(int id) async =>
      _schedule(await _client.post('/recurring-schedules/$id/resume'));

  @override
  Future<RecurringPage<RecurringOccurrence>> occurrences({
    int page = 1,
    String? state,
    int? scheduleId,
  }) async {
    final data = _data(
      await _client.get(
        '/recurring-occurrences',
        query: {
          'page': page,
          'per_page': 15,
          'state': ?state,
          'schedule_id': ?scheduleId,
        },
      ),
    );
    return _page(data, 'occurrences', RecurringOccurrence.fromJson);
  }

  @override
  Future<RecurringOccurrence> occurrence(int id) async =>
      _occurrence(await _client.get('/recurring-occurrences/$id'));

  @override
  Future<RecurringConfirmationResult> confirm(
    int id,
    Map<String, dynamic> payload,
  ) async {
    final data = _data(
      await _client.post(
        '/recurring-occurrences/$id/confirmation',
        data: payload,
      ),
    );
    final occurrence = data['occurrence'];
    final transaction = data['transaction'];
    if (occurrence is! Map || transaction is! Map) {
      throw const FormatException('Invalid confirmation response');
    }
    return RecurringConfirmationResult(
      RecurringOccurrence.fromJson(Map<String, dynamic>.from(occurrence)),
      Transaction.fromJson(Map<String, dynamic>.from(transaction)),
    );
  }

  @override
  Future<RecurringOccurrence> skip(int id) async =>
      _occurrence(await _client.post('/recurring-occurrences/$id/skip'));
  @override
  Future<RecurringOccurrence> reopen(int id) async =>
      _occurrence(await _client.post('/recurring-occurrences/$id/reopen'));
  @override
  Future<RecurringForecast> forecast({int? accountId}) async =>
      RecurringForecast.fromJson(
        _data(
          await _client.get(
            '/recurring-forecasts',
            query: {'account_id': ?accountId},
          ),
        ),
      );
}

class RecurringConfirmationResult {
  const RecurringConfirmationResult(this.occurrence, this.transaction);
  final RecurringOccurrence occurrence;
  final Transaction transaction;
}

Map<String, dynamic> _data(Map<String, dynamic> response) {
  if (response['success'] != true || response['data'] is! Map) {
    throw const FormatException('Invalid recurring API envelope');
  }
  return Map<String, dynamic>.from(response['data'] as Map);
}

RecurringSchedule _schedule(Map<String, dynamic> response) {
  final raw = _data(response)['schedule'];
  if (raw is! Map) throw const FormatException('Invalid schedule envelope');
  return RecurringSchedule.fromJson(Map<String, dynamic>.from(raw));
}

RecurringOccurrence _occurrence(Map<String, dynamic> response) {
  final raw = _data(response)['occurrence'];
  if (raw is! Map) throw const FormatException('Invalid occurrence envelope');
  return RecurringOccurrence.fromJson(Map<String, dynamic>.from(raw));
}

RecurringPage<T> _page<T>(
  Map<String, dynamic> data,
  String key,
  T Function(Map<String, dynamic>) read,
) {
  final raw = data[key];
  final pagination = data['pagination'];
  if (raw is! List || pagination is! Map) {
    throw FormatException('Invalid $key page');
  }
  return RecurringPage(
    raw
        .map((e) => read(Map<String, dynamic>.from(e as Map)))
        .toList(growable: false),
    RecurringPagination.fromJson(Map<String, dynamic>.from(pagination)),
  );
}
