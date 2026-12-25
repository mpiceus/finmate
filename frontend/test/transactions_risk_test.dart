import 'dart:async';

import 'package:dio/dio.dart';
import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/core/network/api_exception.dart';
import 'package:finmate_app/core/theme/finmate_theme.dart';
import 'package:finmate_app/features/accounts/data/models/account.dart';
import 'package:finmate_app/features/categories/data/models/category.dart';
import 'package:finmate_app/features/transactions/data/models/transaction.dart';
import 'package:finmate_app/features/transactions/data/models/transaction_filter.dart';
import 'package:finmate_app/features/transactions/data/models/transaction_page.dart';
import 'package:finmate_app/features/transactions/data/transactions_repository.dart';
import 'package:finmate_app/features/transactions/presentation/providers/transactions_controller.dart';
import 'package:finmate_app/features/transactions/presentation/screens/transaction_detail_screen.dart';
import 'package:finmate_app/features/transactions/presentation/screens/transaction_form_screen.dart';
import 'package:finmate_app/features/transactions/presentation/screens/transactions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  final original = Transaction.fromJson(_json()
    ..['transaction_id'] = 10
    ..['amount'] = '100'
    ..['category_id'] = 12
    ..['location'] = 'HN');
  test('TC-UT-TXN-001 changed amount only', () {
    expect(TransactionDraft.fromTransaction(original).copyWith(amount: '200').changedPayload(original), {'amount': '200'});
  });
  test('TC-UT-TXN-002 clear note', () {
    expect(TransactionDraft.fromTransaction(original).copyWith(note: '').changedPayload(original), {'note': null});
  });
  test('TC-UT-TXN-003 clear location', () {
    expect(TransactionDraft.fromTransaction(original).copyWith(location: '').changedPayload(original), {'location': null});
  });
  test('TC-UT-TXN-004 unchanged edit skips PATCH', () async {
    final repo = _FakeRepository(mutationError: StateError('unexpected PATCH'));
    final c = ProviderContainer(overrides: [transactionsRepositoryProvider.overrideWithValue(repo)]);
    addTearDown(c.dispose);
    final m = c.read(transactionMutationProvider.notifier)..startEdit(original);
    expect((await m.edit(original))?.transaction, same(original));
  });
  test('TC-UT-TXN-005 editing preserves pending state', () async {
    final repo = _PendingRepository();
    final c = ProviderContainer(overrides: [transactionsRepositoryProvider.overrideWithValue(repo)]);
    addTearDown(c.dispose);
    final m = c.read(transactionMutationProvider.notifier)..startEdit(original);
    final pending = m.create();
    final before = c.read(transactionMutationProvider).isSubmitting;
    m.updateDraft(c.read(transactionMutationProvider).draft.copyWith(amount: '200'));
    final after = c.read(transactionMutationProvider).isSubmitting;
    repo.pending.completeError(const NetworkApiException());
    await pending;
    expect(before, isTrue);
    expect(after, isTrue);
  });
  test('TC-UT-TXN-006 retry page after network failure', () async {
    final repo = _RetryRepository();
    final c = ProviderContainer(overrides: [transactionsRepositoryProvider.overrideWithValue(repo)]);
    addTearDown(c.dispose);
    final m = c.read(transactionsControllerProvider.notifier);
    await m.load();
    await m.loadMore();
    expect(c.read(transactionsControllerProvider).items.map((e)=>e.id), [10]);
    expect(c.read(transactionsControllerProvider).isLoadingMore, isFalse);
    await m.loadMore();
    expect(c.read(transactionsControllerProvider).items.map((e)=>e.id), [10,11]);
  });
  for (final entry in [
    (249, TransactionType.income, '100000', 11, null),
    (250, TransactionType.expense, '100000', 12, null),
    (251, TransactionType.transfer, '100000', null, 2),
    (252, TransactionType.expense, '0.01', 12, null),
  ]) {
    test('TC-IT-TXN-${entry.$1} draft to HTTP contract', () async {
      RequestOptions? request;
      final draft = TransactionDraft(type: entry.$2, amount: entry.$3,
        accountId: 1, categoryId: entry.$4, destinationAccountId: entry.$5,
        date: DateTime(2026,12,20));
      final repo = ApiTransactionsRepository(_client((options) {
        request = options;
        return {'success':true,'data':{'transaction':_json()
          ..['transaction_type']=entry.$2.wireValue
          ..['amount']=entry.$3
          ..['category_id']=entry.$4
          ..['destination_account_id']=entry.$5}};
      }));
      final result = await repo.createTransaction(draft.createPayload());
      expect(request!.method,'POST');
      expect(request!.path,endsWith('/transactions'));
      expect(request!.data, {
        'transaction_type':entry.$2.wireValue,'amount':entry.$3,
        'account_id':1,'transaction_date':BusinessDate.serialize(DateTime(2026,12,20)),
        if(entry.$4!=null) 'category_id':entry.$4,
        if(entry.$5!=null) 'destination_account_id':entry.$5,
      });
      expect(result.transaction.amount,entry.$3);
      expect(result.transaction.type,entry.$2);
    });
  }

}
class _PendingRepository extends _FakeRepository {
  final pending = Completer<TransactionMutationResult>();
  @override
  Future<TransactionMutationResult> createTransaction(Map<String,dynamic> payload) => pending.future;
}
class _RetryRepository extends _FakeRepository {
  int attempts = 0;
  @override
  Future<TransactionPage> getTransactions(TransactionFilter filter, int page) async {
    if (page == 1) return _page([_transaction(10)], last: 2);
    if (attempts++ == 0) throw const NetworkApiException();
    return _page([_transaction(11)], page: 2, last: 2);
  }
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

Map<String, dynamic> _json() => {
  'transaction_id': 7,
  'account_id': 1,
  'category_id': 3,
  'transaction_type': 'EXPENSE',
  'amount': '685000.49',
  'transaction_date': '2026-10-28T00:00:00.000000Z',
  'note': 'Lunch',
  'location': null,
  'image': null,
  'destination_account_id': null,
  'status': 'COMPLETED',
};

Transaction _transaction(
  int id, {
  TransactionType type = TransactionType.expense,
  TransactionStatus status = TransactionStatus.completed,
}) => Transaction.fromJson(
  _json()
    ..['transaction_id'] = id
    ..['transaction_type'] = type.wireValue
    ..['status'] = status.wireValue
    ..['category_id'] = type == TransactionType.transfer ? null : 3
    ..['destination_account_id'] = type == TransactionType.transfer ? 2 : null,
);

TransactionPage _page(List<Transaction> items, {int page = 1, int last = 1}) =>
    TransactionPage(
      items: items,
      pagination: TransactionPagination(
        currentPage: page,
        perPage: 15,
        total: items.length,
        lastPage: last,
      ),
    );

class _FakeRepository implements TransactionsRepository {
  _FakeRepository({this.pages = const {}, this.mutationError});
  final Map<int, TransactionPage> pages;
  final Object? mutationError;
  final List<int> cancelledIds = [];
  @override
  Future<TransactionPage> getTransactions(
    TransactionFilter filter,
    int page,
  ) async => pages[page] ?? _page([]);
  @override
  Future<Transaction> getTransaction(int id) async => _transaction(id);
  @override
  Future<TransactionMutationResult> createTransaction(
    Map<String, dynamic> payload,
  ) async {
    if (mutationError != null) throw mutationError!;
    return TransactionMutationResult(transaction: _transaction(9));
  }

  @override
  Future<TransactionMutationResult> updateTransaction(
    int id,
    Map<String, dynamic> payload,
  ) async {
    if (mutationError != null) throw mutationError!;
    return TransactionMutationResult(transaction: _transaction(id));
  }

  @override
  Future<void> cancelTransaction(int id) async {
    cancelledIds.add(id);
    if (mutationError != null) throw mutationError!;
  }
}

class _DeferredRepository extends _FakeRepository {
  _DeferredRepository(this.first, this.second);
  final Completer<TransactionPage> first;
  final Completer<TransactionPage> second;
  var calls = 0;
  @override
  Future<TransactionPage> getTransactions(TransactionFilter filter, int page) =>
      calls++ == 0 ? first.future : second.future;
}

TransactionLookups _lookups() => TransactionLookups(
  accounts: {
    1: Account.fromJson({
      'account_id': 1,
      'account_name': 'Cash',
      'account_type': 'CASH',
      'bank_name': null,
      'bank_account_number': null,
      'initial_balance': '0.00',
      'current_balance': '100.00',
      'status': 'ACTIVE',
      'created_at': null,
    }),
    2: Account.fromJson({
      'account_id': 2,
      'account_name': 'Savings',
      'account_type': 'SAVINGS',
      'bank_name': 'Bank',
      'bank_account_number': '123',
      'initial_balance': '0.00',
      'current_balance': '100.00',
      'status': 'ACTIVE',
      'created_at': null,
    }),
  },
  categories: {
    3: Category.fromJson({
      'category_id': 3,
      'category_name': 'Food',
      'category_type': 'EXPENSE',
      'icon': 'food',
      'need_type': 'ESSENTIAL',
      'status': 'ACTIVE',
      'parent_category_id': null,
      'is_available_for_transactions': true,
      'children': [
        {
          'category_id': 5,
          'category_name': 'Dining Out',
          'category_type': 'EXPENSE',
          'icon': 'food',
          'need_type': 'WANT',
          'status': 'ACTIVE',
          'parent_category_id': 3,
          'is_available_for_transactions': true,
          'children': [],
        },
      ],
    }),
    5: Category.fromJson({
      'category_id': 5,
      'category_name': 'Dining Out',
      'category_type': 'EXPENSE',
      'icon': 'food',
      'need_type': 'WANT',
      'status': 'ACTIVE',
      'parent_category_id': 3,
      'is_available_for_transactions': true,
      'children': [],
    }),
    4: Category.fromJson({
      'category_id': 4,
      'category_name': 'Salary',
      'category_type': 'INCOME',
      'icon': 'saving',
      'need_type': null,
      'status': 'ACTIVE',
      'parent_category_id': null,
      'is_available_for_transactions': true,
      'children': [],
    }),
  },
);
