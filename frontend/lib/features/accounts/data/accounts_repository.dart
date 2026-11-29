import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import 'models/account.dart';
import 'models/account_page.dart';
import 'models/account_summary.dart';

enum AccountsFilter { all, active, inactive }

abstract interface class AccountsRepository {
  Future<AccountPage> getAccounts({
    required AccountsFilter filter,
    required int page,
    int perPage = 15,
  });

  Future<AccountSummary> getSummary();
  Future<Account> getAccount(int id);
  Future<Account> createAccount(Map<String, dynamic> payload);
  Future<Account> updateAccount(int id, Map<String, dynamic> payload);
}

final accountsRepositoryProvider = Provider<AccountsRepository>(
  (ref) => ApiAccountsRepository(ref.watch(apiClientProvider)),
);

class ApiAccountsRepository implements AccountsRepository {
  const ApiAccountsRepository(this._client);
  final ApiClient _client;

  @override
  Future<AccountPage> getAccounts({
    required AccountsFilter filter,
    required int page,
    int perPage = 15,
  }) async {
    final response = await _client.get(
      '/accounts',
      query: {
        'page': page,
        'per_page': perPage,
        if (filter != AccountsFilter.all)
          'status': filter == AccountsFilter.active ? 'ACTIVE' : 'INACTIVE',
      },
    );
    return AccountPage.fromJson(_data(response));
  }

  @override
  Future<AccountSummary> getSummary() async {
    final response = await _client.get('/accounts/summary');
    return AccountSummary.fromJson(_data(response));
  }

  @override
  Future<Account> getAccount(int id) async {
    final response = await _client.get('/accounts/$id');
    return Account.fromJson(_accountData(_data(response)));
  }

  @override
  Future<Account> createAccount(Map<String, dynamic> payload) async {
    final response = await _client.post('/accounts', data: payload);
    return Account.fromJson(_accountData(_data(response)));
  }

  @override
  Future<Account> updateAccount(int id, Map<String, dynamic> payload) async {
    final response = await _client.patch('/accounts/$id', data: payload);
    return Account.fromJson(_accountData(_data(response)));
  }
}

Map<String, dynamic> _data(Map<String, dynamic> response) {
  final data = response['data'];
  if (data is! Map) throw const FormatException('Invalid API response data');
  return Map<String, dynamic>.from(data);
}

Map<String, dynamic> _accountData(Map<String, dynamic> data) {
  final account = data['account'];
  if (account is! Map) {
    throw const FormatException('Invalid account response data');
  }
  return Map<String, dynamic>.from(account);
}
