import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import 'models/report_models.dart';
import '../../recurring/data/models/recurring_models.dart';

abstract interface class ReportsRepository {
  Future<OverviewReport> overview(ReportPeriod period);
  Future<CashFlowReport> cashFlow(ReportPeriod period);
  Future<CategoryReport> categories(ReportPeriod period);
  Future<SavingGoalsReport> savingGoals(ReportPeriod period);
  Future<RecurringReport> recurring();
}

final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => ApiReportsRepository(ref.watch(apiClientProvider)),
);

class ApiReportsRepository implements ReportsRepository {
  const ApiReportsRepository(this._client);
  final ApiClient _client;
  @override
  Future<OverviewReport> overview(ReportPeriod period) async =>
      OverviewReport.fromJson(
        _data(await _client.get('/reports/overview', query: period.query)),
      );
  @override
  Future<CashFlowReport> cashFlow(ReportPeriod period) async =>
      CashFlowReport.fromJson(
        _data(await _client.get('/reports/cash-flow', query: period.query)),
      );
  @override
  Future<CategoryReport> categories(ReportPeriod period) async =>
      CategoryReport.fromJson(
        _data(
          await _client.get(
            '/reports/categories',
            query: {...period.query, 'type': 'EXPENSE'},
          ),
        ),
      );
  @override
  Future<SavingGoalsReport> savingGoals(ReportPeriod period) async =>
      SavingGoalsReport.fromJson(
        _data(await _client.get('/reports/saving-goals', query: period.query)),
      );
  @override
  Future<RecurringReport> recurring() async =>
      RecurringReport.fromJson(_data(await _client.get('/reports/recurring')));
}

Map<String, dynamic> _data(Map<String, dynamic> response) {
  if (response['success'] != true || response['message'] is! String) {
    throw const FormatException('Invalid report response envelope');
  }
  return strictMap(response['data'], 'report data');
}
