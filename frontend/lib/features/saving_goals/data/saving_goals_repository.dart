import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import 'models/saving_goal.dart';
import 'models/saving_goal_page.dart';

class GoalMutationResult {
  const GoalMutationResult({
    this.contribution,
    this.release,
    required this.summary,
  });
  final GoalContribution? contribution;
  final GoalContribution? release;
  final GoalProjection summary;
}

class GoalCompletionResult {
  const GoalCompletionResult({required this.goal, required this.transactions});
  final SavingGoal goal;
  final List<Map<String, dynamic>> transactions;
}

abstract interface class SavingGoalsRepository {
  Future<SavingGoalPage> getGoals({
    SavingGoalStatus? status,
    int page = 1,
    int perPage = 15,
  });
  Future<SavingGoal> getGoal(int id);
  Future<GoalProjection> getSummary(int id);
  Future<GoalProjection> getForecast(int id);
  Future<List<ReservationAccount>> getReservations();
  Future<List<GoalContribution>> getContributions(int id);
  Future<SavingGoal> createGoal(Map<String, dynamic> payload);
  Future<SavingGoal> updateGoal(int id, Map<String, dynamic> payload);
  Future<void> cancelGoal(int id);
  Future<GoalMutationResult> contribute(int id, Map<String, dynamic> payload);
  Future<GoalMutationResult> release(
    int id,
    int contributionId,
    Map<String, dynamic> payload,
  );
  Future<GoalCompletionResult> complete(int id, Map<String, dynamic> payload);
}

final savingGoalsRepositoryProvider = Provider<SavingGoalsRepository>(
  (ref) => ApiSavingGoalsRepository(ref.watch(apiClientProvider)),
);

class ApiSavingGoalsRepository implements SavingGoalsRepository {
  const ApiSavingGoalsRepository(this._client);
  final ApiClient _client;
  @override
  Future<SavingGoalPage> getGoals({
    SavingGoalStatus? status,
    int page = 1,
    int perPage = 15,
  }) async => SavingGoalPage.fromJson(
    _data(
      await _client.get(
        '/saving-goals',
        query: {
          'page': page,
          'per_page': perPage,
          if (status != null) 'status': status.wireValue,
        },
      ),
    ),
  );
  @override
  Future<SavingGoal> getGoal(int id) => _goal(_client.get('/saving-goals/$id'));
  @override
  Future<GoalProjection> getSummary(int id) async => GoalProjection.fromJson(
    _projectionData(await _client.get('/saving-goals/$id/summary'), id),
  );
  @override
  Future<GoalProjection> getForecast(int id) async => GoalProjection.fromJson(
    _projectionData(await _client.get('/saving-goals/$id/forecast'), id),
  );
  @override
  Future<List<ReservationAccount>> getReservations() async {
    final raw = _data(
      await _client.get('/saving-goals/reservations'),
    )['accounts'];
    if (raw is! List) {
      throw const FormatException('Invalid reservations envelope');
    }
    return raw
        .map((item) {
          if (item is! Map) {
            throw const FormatException('Invalid reservation item');
          }
          return ReservationAccount.fromJson(Map<String, dynamic>.from(item));
        })
        .toList(growable: false);
  }

  @override
  Future<List<GoalContribution>> getContributions(int id) async {
    final raw = _data(
      await _client.get('/saving-goals/$id/contributions'),
    )['contributions'];
    if (raw is! List) {
      throw const FormatException('Invalid contributions envelope');
    }
    return raw
        .map((item) {
          if (item is! Map) {
            throw const FormatException('Invalid contribution item');
          }
          return GoalContribution.fromJson(Map<String, dynamic>.from(item));
        })
        .toList(growable: false);
  }

  @override
  Future<SavingGoal> createGoal(Map<String, dynamic> payload) =>
      _goal(_client.post('/saving-goals', data: payload));
  @override
  Future<SavingGoal> updateGoal(int id, Map<String, dynamic> payload) =>
      _goal(_client.patch('/saving-goals/$id', data: payload));
  @override
  Future<void> cancelGoal(int id) => _client.delete('/saving-goals/$id');
  @override
  Future<GoalMutationResult> contribute(int id, Map<String, dynamic> payload) =>
      _ledger(
        _client.post('/saving-goals/$id/contributions', data: payload),
        contribution: true,
      );
  @override
  Future<GoalMutationResult> release(
    int id,
    int contributionId,
    Map<String, dynamic> payload,
  ) => _ledger(
    _client.post(
      '/saving-goals/$id/contributions/$contributionId/releases',
      data: payload,
    ),
    contribution: false,
  );
  @override
  Future<GoalCompletionResult> complete(
    int id,
    Map<String, dynamic> payload,
  ) async {
    final data = _data(
      await _client.post('/saving-goals/$id/completion', data: payload),
    );
    final goal = data['goal'];
    final transactions = data['transactions'];
    if (goal is! Map || transactions is! List) {
      throw const FormatException('Invalid goal completion envelope');
    }
    return GoalCompletionResult(
      goal: SavingGoal.fromJson(Map<String, dynamic>.from(goal)),
      transactions: transactions
          .map((item) {
            if (item is! Map) {
              throw const FormatException('Invalid completion transaction');
            }
            return Map<String, dynamic>.from(item);
          })
          .toList(growable: false),
    );
  }

  Future<SavingGoal> _goal(Future<Map<String, dynamic>> response) async {
    final raw = _data(await response)['goal'];
    if (raw is! Map) {
      throw const FormatException('Invalid saving goal envelope');
    }
    return SavingGoal.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<GoalMutationResult> _ledger(
    Future<Map<String, dynamic>> response, {
    required bool contribution,
  }) async {
    final data = _data(await response);
    final entry = data[contribution ? 'contribution' : 'release'];
    final summary = data['goal_summary'];
    if (entry is! Map || summary is! Map) {
      throw const FormatException('Invalid goal ledger mutation envelope');
    }
    final parsed = GoalContribution.fromJson(Map<String, dynamic>.from(entry));
    return GoalMutationResult(
      contribution: contribution ? parsed : null,
      release: contribution ? null : parsed,
      summary: GoalProjection.fromJson(Map<String, dynamic>.from(summary)),
    );
  }
}

Map<String, dynamic> _data(Map<String, dynamic> response) {
  final data = response['data'];
  if (data is! Map) throw const FormatException('Invalid saving goal API data');
  return Map<String, dynamic>.from(data);
}

Map<String, dynamic> _projectionData(
  Map<String, dynamic> response,
  int expectedId,
) {
  final data = _data(response);
  if (goalInt(data, 'goal_id') != expectedId) {
    throw const FormatException('Mismatched goal projection');
  }
  return data;
}
