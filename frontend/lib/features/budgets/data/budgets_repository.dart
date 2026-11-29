import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import 'models/budget.dart';
import 'models/budget_page.dart';

abstract interface class BudgetsRepository {
  Future<BudgetPage> getBudgets({
    BudgetStatus? status,
    int page = 1,
    int perPage = 15,
  });
  Future<Budget> getBudget(int id);
  Future<BudgetSummary> getSummary(int id);
  Future<Budget> createBudget(Map<String, dynamic> payload);
  Future<Budget> updateBudget(int id, Map<String, dynamic> payload);
  Future<void> deactivateBudget(int id);
}

final budgetsRepositoryProvider = Provider<BudgetsRepository>(
  (ref) => ApiBudgetsRepository(ref.watch(apiClientProvider)),
);

class ApiBudgetsRepository implements BudgetsRepository {
  const ApiBudgetsRepository(this._client);
  final ApiClient _client;
  @override
  Future<BudgetPage> getBudgets({
    BudgetStatus? status,
    int page = 1,
    int perPage = 15,
  }) async => BudgetPage.fromJson(
    _data(
      await _client.get(
        '/budgets',
        query: {
          'page': page,
          'per_page': perPage,
          if (status != null) 'status': status.wireValue,
        },
      ),
    ),
  );
  @override
  Future<Budget> getBudget(int id) async =>
      _budget(await _client.get('/budgets/$id'));
  @override
  Future<BudgetSummary> getSummary(int id) async {
    final data = _data(await _client.get('/budgets/$id/summary'));
    if (data['budget_id'] is! int || data['summary'] is! Map) {
      throw const FormatException('Invalid budget summary envelope');
    }
    return BudgetSummary.fromJson(
      Map<String, dynamic>.from(data['summary'] as Map),
    );
  }

  @override
  Future<Budget> createBudget(Map<String, dynamic> payload) async =>
      _budget(await _client.post('/budgets', data: payload));
  @override
  Future<Budget> updateBudget(int id, Map<String, dynamic> payload) async =>
      _budget(await _client.patch('/budgets/$id', data: payload));
  @override
  Future<void> deactivateBudget(int id) => _client.delete('/budgets/$id');
}

Map<String, dynamic> _data(Map<String, dynamic> response) {
  final data = response['data'];
  if (data is! Map) throw const FormatException('Invalid budget API data');
  return Map<String, dynamic>.from(data);
}

Budget _budget(Map<String, dynamic> response) {
  final data = _data(response);
  final raw = data['budget'];
  if (raw is! Map) {
    throw const FormatException('Invalid budget response envelope');
  }
  return Budget.fromJson(Map<String, dynamic>.from(raw));
}
