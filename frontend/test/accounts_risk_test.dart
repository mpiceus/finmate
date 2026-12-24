import 'dart:async';
import 'package:finmate_app/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:finmate_app/features/accounts/presentation/screens/account_detail_screen.dart';
import 'package:dio/dio.dart';
import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/features/home/presentation/providers/home_controller.dart';
import 'package:finmate_app/core/network/api_exception.dart';
import 'package:finmate_app/features/accounts/data/accounts_repository.dart';
import 'package:finmate_app/features/accounts/data/models/account.dart';
import 'package:finmate_app/features/accounts/data/models/account_page.dart';
import 'package:finmate_app/features/accounts/data/models/account_summary.dart';
import 'package:finmate_app/features/accounts/presentation/providers/accounts_controller.dart';
import 'package:finmate_app/features/accounts/presentation/screens/account_form_screen.dart';
import 'package:finmate_app/core/theme/finmate_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('TC-UT-ACC-013 filter change releases stale pagination', () async {
    final repo = _Repo();
    final c = _container(repo);
    final controller = c.read(accountsControllerProvider.notifier);
    await controller.load(refreshSummary: false);
    final old = controller.loadMore();
    expect(c.read(accountsControllerProvider).isLoadingMore, isTrue);
    await controller.changeFilter(AccountsFilter.inactive);
    repo.next.complete(_page(2, 2, 2));
    await old;
    final state = c.read(accountsControllerProvider);
    expect(state.accounts.map((a) => a.id), [3]);
    expect(state.isLoadingMore, isFalse);
    expect(state.canLoadMore, isTrue);
  });

  test('TC-UT-ACC-014 filter change does not strand summary', () async {
    final repo = _Repo();
    final c = _container(repo);
    final controller = c.read(accountsControllerProvider.notifier);
    await controller.load();
    expect(c.read(accountsControllerProvider).isSummaryLoading, isTrue);
    await controller.changeFilter(AccountsFilter.inactive);
    repo.summary.complete(_summary());
    await Future<void>.delayed(Duration.zero);
    final state = c.read(accountsControllerProvider);
    expect(state.isSummaryLoading, isFalse);
    expect(state.summary?.activeTotalBalance, '100.00');
  });

  test('TC-UT-ACC-015 unchanged edit sends no PATCH', () async {
    final repo = _Repo();
    final c = _container(repo);
    final original = _account(1);
    final controller = c.read(accountMutationProvider.notifier);
    controller.startEdit(original);
    expect(await controller.edit(original), same(original));
    expect(repo.updates, isEmpty);
  });

  test('TC-UT-ACC-016 payload preserves leading zero and excludes system fields', () {
    final payload = const AccountDraft(name: 'A', bankName: 'Bank',
      bankAccountNumber: '00123').createPayload();
    expect(payload['bank_account_number'], '00123');
    for (final key in ['current_balance', 'user_id', 'status', 'account_id']) {
      expect(payload.containsKey(key), isFalse, reason: key);
    }
  });

  testWidgets('TC-IT-ACC-158 blank optional initial balance permits create', (tester) async {
    tester.view.physicalSize = const Size(480, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = _Repo();
    await tester.pumpWidget(ProviderScope(
      overrides: [accountsRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(theme: FinMateTheme.light(), home: const AccountFormScreen()),
    ));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(4));
    await tester.enterText(fields.at(0), 'A');
    await tester.enterText(fields.at(1), 'Bank');
    await tester.enterText(fields.at(2), '00123');
    await tester.enterText(fields.at(3), '');
    final save = find.text('Add Account').last;
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pump();
    // Keep response pending: test submission, not navigation.
    expect(repo.creates, hasLength(1));
    final payload = repo.creates.single;
    expect(!payload.containsKey('initial_balance') ||
      num.tryParse(payload['initial_balance'].toString()) == 0, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  for (final entry in <(int, int, String)>[
    (159, 0, ''), (160, 1, ''), (161, 2, ''),
    (165, 3, '-0.01'), (166, 3, '10000000000000'),
    (167, 3, '0.001'), (168, 3, 'abc'),
  ]) {
    testWidgets('TC-IT-ACC-${entry.$1} rejects invalid form value', (tester) async {
      final repo = _Repo();
      await _fillForm(tester, repo, field: entry.$2, value: entry.$3);
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(repo.creates, isEmpty);
      expect(find.text(entry.$2 == 3
        ? 'Enter a non-negative amount with up to 2 decimals.'
        : 'This field is required.'), findsOneWidget);
    });
  }
  for (final entry in <(int, String)>[
    (162, '0'), (163, '0.01'), (164, '9999999999999.99'),
  ]) {
    testWidgets('TC-IT-ACC-${entry.$1} preserves valid balance', (tester) async {
      final repo = _Repo();
      await _fillForm(tester, repo, field: 3, value: entry.$2);
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(repo.creates, hasLength(1));
      expect(repo.creates.single['initial_balance'], entry.$2);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
  testWidgets('TC-IT-ACC-169 pending submit disables duplicate tap', (tester) async {
    final repo = _Repo();
    await _fillForm(tester, repo);
    final button = find.byType(FilledButton);
    await tester.tap(button);
    await tester.pump();
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    await tester.tap(button);
    await tester.pump();
    expect(repo.creates, hasLength(1));
    await tester.pumpWidget(const SizedBox.shrink());
  });
  for (final entry in <(int, int, String, int)>[
    (170, 0, 'account_name', 101),
    (171, 1, 'bank_name', 101),
    (172, 2, 'bank_account_number', 51),
  ]) {
    testWidgets('TC-IT-ACC-${entry.$1} maps server field validation', (tester) async {
      final repo = _Repo();
      final value = List.filled(entry.$4, 'A').join();
      await _fillForm(tester, repo, field: entry.$2, value: value);
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(repo.creates, hasLength(1));
      repo.createResult.completeError(ValidationApiException('Invalid', {
        entry.$3: ['Too long'],
      }));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Too long'), findsOneWidget);
      expect(tester.widget<TextFormField>(find.byType(TextFormField).at(entry.$2))
        .controller!.text, value);
      expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNotNull);
    });
  }

  for (final entry in <(int, AccountsFilter, int, int, String?)>[
    (173, AccountsFilter.active, 2, 15, 'ACTIVE'),
    (174, AccountsFilter.inactive, 1, 15, 'INACTIVE'),
    (175, AccountsFilter.all, 1, 100, null),
  ]) {
    test('TC-IT-ACC-${entry.$1} list HTTP contract', () async {
      final requests = <RequestOptions>[];
      final repo = _httpRepo(requests, {
        'accounts': [_json(7)],
        'pagination': {'current_page': entry.$3, 'per_page': entry.$4,
          'total': 1, 'last_page': entry.$3},
      });
      final result = await repo.getAccounts(filter: entry.$2, page: entry.$3, perPage: entry.$4);
      final req = requests.single;
      expect(req.method, 'GET');
      expect(req.path, '/accounts');
      expect(req.queryParameters, {'page': entry.$3, 'per_page': entry.$4,
        if (entry.$5 != null) 'status': entry.$5});
      expect(result.accounts.single.id, 7);
      expect(result.pagination.currentPage, entry.$3);
    });
  }
  test('TC-IT-ACC-176 summary HTTP contract preserves totals', () async {
    final requests = <RequestOptions>[];
    final repo = _httpRepo(requests, {
      'total_balance': '100.00', 'active_total_balance': '100.00',
      'all_total_balance': '150.00', 'cash_balance': '20.00',
      'bank_balance': '80.00', 'accounts_count': 2, 'all_accounts_count': 3,
    });
    final result = await repo.getSummary();
    expect(requests.single.method, 'GET');
    expect(requests.single.path, '/accounts/summary');
    expect(result.activeTotalBalance, '100.00');
    expect(result.allTotalBalance, '150.00');
    expect(result.cashBalance, '20.00');
    expect(result.bankBalance, '80.00');
    expect(result.accountsCount, 2);
    expect(result.allAccountsCount, 3);
  });
  test('TC-IT-ACC-177 detail HTTP contract', () async {
    final requests = <RequestOptions>[];
    final repo = _httpRepo(requests, {'account': _json(7)});
    final result = await repo.getAccount(7);
    expect(requests.single.method, 'GET');
    expect(requests.single.path, '/accounts/7');
    expect(result.id, 7);
  });
  test('TC-IT-ACC-178 create HTTP contract', () async {
    final requests = <RequestOptions>[];
    final repo = _httpRepo(requests, {'account': _json(7)});
    final payload = const AccountDraft(name: 'Account 7', bankName: 'Bank',
      bankAccountNumber: '00123', initialBalance: '100.00').createPayload();
    final result = await repo.createAccount(payload);
    expect(requests.single.method, 'POST');
    expect(requests.single.path, '/accounts');
    expect(requests.single.data, payload);
    expect(result.id, 7);
    expect(result.type, AccountType.regular);
  });
  test('TC-IT-ACC-179 update HTTP contract', () async {
    final requests = <RequestOptions>[];
    final repo = _httpRepo(requests, {'account': _json(7)..['account_name'] = 'Renamed'});
    final result = await repo.updateAccount(7, {'account_name': 'Renamed'});
    expect(requests.single.method, 'PATCH');
    expect(requests.single.path, '/accounts/7');
    expect(requests.single.data, {'account_name': 'Renamed'});
    expect(result.name, 'Renamed');
  });
  test('TC-IT-ACC-180 reactivation refreshes list detail and Home', () async {
    final repo = _Repo();
    repo.summary.complete(_summary());
    final c = _container(repo);
    final subscription = c.listen(accountDetailProvider(3), (_, _) {});
    addTearDown(subscription.close);
    await c.read(accountDetailProvider(3).future);
    final before = c.read(homeRefreshSignalProvider);
    final result = await c.read(accountMutationProvider.notifier)
      .setStatus(_account(3), AccountStatus.active);
    await c.pump();
    final detail = await c.read(accountDetailProvider(3).future);
    expect(repo.updates.single, {'status': 'ACTIVE'});
    expect(result?.status, AccountStatus.active);
    expect(detail.status, AccountStatus.active);
    expect(repo.detailCalls, greaterThanOrEqualTo(2));
    expect(repo.listCalls, 1);
    expect(c.read(homeRefreshSignalProvider), before + 1);
  });
  test('TC-IT-ACC-181 rejected status change does not refresh', () async {
    final repo = _Repo()..updateError = const ConflictApiException('Rejected');
    final c = _container(repo);
    final before = c.read(homeRefreshSignalProvider);
    final result = await c.read(accountMutationProvider.notifier)
      .setStatus(_account(1), AccountStatus.inactive);
    expect(result, isNull);
    expect(c.read(accountMutationProvider).error, isA<ConflictApiException>());
    expect(c.read(accountMutationProvider).isSubmitting, isFalse);
    expect(repo.listCalls, 0);
    expect(c.read(homeRefreshSignalProvider), before);
  });

  testWidgets('TC-IT-ACC-182 cancel deactivation', (tester) async {
    final repo = _Repo();
    await _detail(tester, repo, 1);
    await _statusDialog(tester, 'Deactivate Account');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repo.updates, isEmpty);
    expect(find.text('Deactivate Account'), findsOneWidget);
  });
  for (final entry in <(int, int, String, String, String)>[
    (183, 1, 'Deactivate', 'INACTIVE', 'Reactivate Account'),
    (184, 3, 'Reactivate', 'ACTIVE', 'Deactivate Account'),
  ]) {
    testWidgets('TC-IT-ACC-${entry.$1} confirms status and refreshes UI', (tester) async {
      final repo = _Repo();
      repo.summary.complete(_summary());
      await _detail(tester, repo, entry.$2);
      await _statusDialog(tester, '${entry.$3} Account');
      await tester.tap(find.widgetWithText(FilledButton, entry.$3));
      await tester.pumpAndSettle();
      expect(repo.updates.single, {'status': entry.$4});
      expect(find.text(entry.$5), findsOneWidget);
    });
  }
  testWidgets('TC-IT-ACC-185 Cash cannot change status from detail', (tester) async {
    final repo = _Repo();
    repo.changed[1] = Account.fromJson(_json(1)
      ..['account_type'] = 'CASH'
      ..['bank_name'] = null
      ..['bank_account_number'] = null);
    await _detail(tester, repo, 1);
    expect(find.text('Protected Account'), findsOneWidget);
    expect(find.text('Deactivate Account'), findsNothing);
    expect(find.text('Reactivate Account'), findsNothing);
    expect(repo.updates, isEmpty);
  });
  testWidgets('TC-IT-ACC-186 pending status request prevents duplicate confirmation', (tester) async {
    final repo = _Repo()..pendingUpdate = Completer<Account>();
    await _detail(tester, repo, 1);
    await _statusDialog(tester, 'Deactivate Account');
    await tester.tap(find.widgetWithText(FilledButton, 'Deactivate'));
    await tester.pumpAndSettle();
    expect(repo.updates, hasLength(1));
    final button = find.widgetWithText(FilledButton, 'Deactivate Account');
    if (button.evaluate().isNotEmpty && tester.widget<FilledButton>(button).onPressed != null) {
      await _statusDialog(tester, 'Deactivate Account');
      await tester.tap(find.widgetWithText(FilledButton, 'Deactivate'));
      await tester.pumpAndSettle();
    }
    expect(repo.updates, hasLength(1));
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('TC-IT-ACC-187 status network failure warns unknown outcome', (tester) async {
    final repo = _Repo()..updateError = const NetworkApiException();
    await _detail(tester, repo, 1);
    await _statusDialog(tester, 'Deactivate Account');
    await tester.tap(find.widgetWithText(FilledButton, 'Deactivate'));
    await tester.pumpAndSettle();
    expect(repo.updates, hasLength(1));
    expect(find.text('The result is unknown. Refresh account details before trying again.'), findsOneWidget);
    expect(find.text('Account deactivated.'), findsNothing);
    expect(find.text('Deactivate Account'), findsOneWidget);
  });

  testWidgets('TC-IT-ACC-188 filter replaces visible accounts', (tester) async {
    final repo = _Repo();
    await _list(tester, repo);
    expect(find.text('Account 1'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Inactive'));
    await tester.pumpAndSettle();
    expect(find.text('Account 1'), findsNothing);
    expect(find.text('Account 3'), findsOneWidget);
  });
  testWidgets('TC-IT-ACC-189 empty inactive list returns to active', (tester) async {
    final repo = _Repo()..emptyInactive = true;
    await _list(tester, repo);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Inactive'));
    await tester.pumpAndSettle();
    expect(find.text('No inactive accounts'), findsOneWidget);
    await tester.tap(find.text('Show Active'));
    await tester.pumpAndSettle();
    expect(find.text('Account 1'), findsOneWidget);
  });
  testWidgets('TC-IT-ACC-190 list retry after network error', (tester) async {
    final repo = _Repo()..failNextList = true;
    await _list(tester, repo);
    expect(find.text('Couldn’t Load Accounts'), findsOneWidget);
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();
    expect(find.text('Account 1'), findsOneWidget);
    expect(repo.listCalls, 2);
  });
  testWidgets('TC-IT-ACC-191 load more appends and ends pagination', (tester) async {
    final repo = _Repo();
    await _list(tester, repo);
    final button = find.byKey(const Key('load-more-accounts'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
    repo.next.complete(_page(2, 2, 2));
    await tester.pumpAndSettle();
    expect(find.text('Account 1'), findsOneWidget);
    expect(find.text('Account 2'), findsOneWidget);
    expect(button, findsNothing);
  });
  test('TC-UT-ACC-017 pagination failure allows retry', () async {
    final repo = _Repo()..failNextPage = true;
    final c = _container(repo);
    final controller = c.read(accountsControllerProvider.notifier);
    await controller.load(refreshSummary: false);
    await controller.loadMore();
    expect(c.read(accountsControllerProvider).accounts.single.id, 1);
    expect(c.read(accountsControllerProvider).isLoadingMore, isFalse);
    expect(c.read(accountsControllerProvider).canLoadMore, isTrue);
    repo.next.complete(_page(2, 2, 2));
    await controller.loadMore();
    expect(c.read(accountsControllerProvider).accounts.map((a) => a.id), [1, 2]);
    expect(c.read(accountsControllerProvider).canLoadMore, isFalse);
  });
  test('TC-IT-ACC-192 lookup loads all pages and preserves status', () async {
    final repo = _Repo();
    final c = _container(repo);
    final result = await c.read(accountLookupProvider.future);
    expect(result.keys, unorderedEquals([1, 3]));
    expect(result[3]?.status, AccountStatus.inactive);
    expect(repo.listQueries, [(AccountsFilter.all, 1, 100), (AccountsFilter.all, 2, 100)]);
  });

}

Future<void> _list(WidgetTester tester, _Repo repo) async {
  tester.view.physicalSize = const Size(480, 1300);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  repo.summary.complete(_summary());
  await tester.pumpWidget(ProviderScope(
    overrides: [accountsRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(theme: FinMateTheme.light(), home: const AccountsScreen()),
  ));
  await tester.pumpAndSettle();
}

Future<void> _detail(WidgetTester tester, _Repo repo, int id) async {
  tester.view.physicalSize = const Size(480, 1100);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(ProviderScope(
    overrides: [accountsRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(theme: FinMateTheme.light(), home: AccountDetailScreen(accountId: id)),
  ));
  await tester.pumpAndSettle();
}
Future<void> _statusDialog(WidgetTester tester, String label) async {
  final button = find.widgetWithText(FilledButton, label);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

ApiAccountsRepository _httpRepo(List<RequestOptions> requests, Map<String, dynamic> data) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
    requests.add(options);
    handler.resolve(Response<Object?>(requestOptions: options, statusCode: 200,
      data: {'success': true, 'data': data}));
  }));
  addTearDown(() => dio.close(force: true));
  return ApiAccountsRepository(ApiClient(dio));
}

Future<void> _fillForm(WidgetTester tester, _Repo repo, {int? field, String? value}) async {
  tester.view.physicalSize = const Size(480, 1100);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(ProviderScope(
    overrides: [accountsRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(theme: FinMateTheme.light(), home: const AccountFormScreen()),
  ));
  await tester.pumpAndSettle();
  final values = ['A', 'Bank', '00123', '0'];
  if (field != null) values[field] = value!;
  for (var i = 0; i < values.length; i++) {
    await tester.enterText(find.byType(TextFormField).at(i), values[i]);
  }
  await tester.ensureVisible(find.byType(FilledButton));
  await tester.pump();
}

ProviderContainer _container(_Repo repo) {
  final c = ProviderContainer(overrides: [accountsRepositoryProvider.overrideWithValue(repo)]);
  addTearDown(c.dispose);
  return c;
}

class _Repo implements AccountsRepository {
  final next = Completer<AccountPage>();
  final summary = Completer<AccountSummary>();
  final createResult = Completer<Account>();
  final creates = <Map<String, dynamic>>[];
  final updates = <Map<String, dynamic>>[];
  int listCalls = 0;
  bool emptyInactive = false;
  bool failNextList = false;
  bool failNextPage = false;
  final listQueries = <(AccountsFilter, int, int)>[];
  int detailCalls = 0;
  Object? updateError;
  Completer<Account>? pendingUpdate;
  final changed = <int, Account>{};
  @override
  Future<AccountPage> getAccounts({required AccountsFilter filter, required int page, int perPage = 15}) async {
    listCalls++;
    listQueries.add((filter, page, perPage));
    if (failNextList) {
      failNextList = false;
      throw const NetworkApiException();
    }
    if (page == 2 && failNextPage) {
      failNextPage = false;
      throw const NetworkApiException();
    }
    if (filter == AccountsFilter.all) return _page(page == 1 ? 1 : 3, page, 2);
    if (filter == AccountsFilter.inactive && emptyInactive) {
      return const AccountPage(accounts: [], pagination: AccountPagination(currentPage: 1, perPage: 15, total: 0, lastPage: 1));
    }
    if (filter == AccountsFilter.active && page == 2) return next.future;
    return _page(filter == AccountsFilter.inactive ? 3 : 1, page, 2);
  }
  @override
  Future<AccountSummary> getSummary() => summary.future;
  @override
  Future<Account> getAccount(int id) async {
    detailCalls++;
    return changed[id] ?? _account(id);
  }
  @override
  Future<Account> createAccount(Map<String, dynamic> payload) {
    creates.add(payload);
    return createResult.future;
  }
  @override
  Future<Account> updateAccount(int id, Map<String, dynamic> payload) async {
    updates.add(payload);
    if (updateError != null) throw updateError!;
    if (pendingUpdate != null) return pendingUpdate!.future;
    final account = Account.fromJson(_json(id)..addAll(payload));
    changed[id] = account;
    return account;
  }
}

Account _account(int id) => Account.fromJson(_json(id));
Map<String, dynamic> _json(int id) => {
  'account_id': id, 'account_name': 'Account $id', 'account_type': 'REGULAR',
  'bank_name': 'Bank', 'bank_account_number': '00123',
  'initial_balance': '100.00', 'current_balance': '100.00',
  'status': id == 3 ? 'INACTIVE' : 'ACTIVE', 'created_at': null,
};
AccountPage _page(int id, int page, int last) => AccountPage(
  accounts: [_account(id)],
  pagination: AccountPagination(currentPage: page, perPage: 15, total: 16, lastPage: last),
);
AccountSummary _summary() => AccountSummary.fromJson({
  'total_balance': '100.00', 'active_total_balance': '100.00',
  'all_total_balance': '100.00', 'cash_balance': '0.00', 'bank_balance': '100.00',
  'accounts_count': 1, 'all_accounts_count': 1,
});
