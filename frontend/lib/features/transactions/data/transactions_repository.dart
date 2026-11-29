import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import 'models/transaction.dart';
import 'models/transaction_filter.dart';
import 'models/transaction_page.dart';

abstract interface class TransactionsRepository {
  Future<TransactionPage> getTransactions(TransactionFilter filter, int page);
  Future<Transaction> getTransaction(int id);
  Future<TransactionMutationResult> createTransaction(
    Map<String, dynamic> payload,
  );
  Future<TransactionMutationResult> updateTransaction(
    int id,
    Map<String, dynamic> payload,
  );
  Future<void> cancelTransaction(int id);
}

final transactionsRepositoryProvider = Provider<TransactionsRepository>(
  (ref) => ApiTransactionsRepository(ref.watch(apiClientProvider)),
);

class ApiTransactionsRepository implements TransactionsRepository {
  const ApiTransactionsRepository(this._client);
  final ApiClient _client;

  @override
  Future<TransactionPage> getTransactions(
    TransactionFilter filter,
    int page,
  ) async {
    final response = await _client.get(
      '/transactions',
      query: filter.query(page: page),
    );
    return TransactionPage.fromJson(_data(response));
  }

  @override
  Future<Transaction> getTransaction(int id) async =>
      _result(await _client.get('/transactions/$id')).transaction;

  @override
  Future<TransactionMutationResult> createTransaction(
    Map<String, dynamic> payload,
  ) => _mutation(_client.post('/transactions', data: payload));

  @override
  Future<TransactionMutationResult> updateTransaction(
    int id,
    Map<String, dynamic> payload,
  ) => _mutation(_client.patch('/transactions/$id', data: payload));

  @override
  Future<void> cancelTransaction(int id) => _client.delete('/transactions/$id');

  Future<TransactionMutationResult> _mutation(
    Future<Map<String, dynamic>> response,
  ) async => _result(await response);
}

Map<String, dynamic> _data(Map<String, dynamic> response) {
  final data = response['data'];
  if (data is! Map) throw const FormatException('Invalid transaction API data');
  return Map<String, dynamic>.from(data);
}

TransactionMutationResult _result(Map<String, dynamic> response) {
  final data = _data(response);
  final raw = data['transaction'];
  final warnings = data['reservation_warnings'];
  if (raw is! Map || (warnings != null && warnings is! List)) {
    throw const FormatException('Invalid transaction response envelope');
  }
  return TransactionMutationResult(
    transaction: Transaction.fromJson(Map<String, dynamic>.from(raw)),
    warnings: warnings == null
        ? const []
        : warnings
              .map(
                (item) => ReservationWarning.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
              )
              .toList(growable: false)
              .cast<ReservationWarning>(),
  );
}
