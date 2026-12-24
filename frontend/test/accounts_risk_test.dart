import 'dart:async';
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
  @override
  Future<AccountPage> getAccounts({required AccountsFilter filter, required int page, int perPage = 15}) async {
    if (filter == AccountsFilter.active && page == 2) return next.future;
    return _page(filter == AccountsFilter.inactive ? 3 : 1, page, 2);
  }
  @override
  Future<AccountSummary> getSummary() => summary.future;
  @override
  Future<Account> getAccount(int id) async => _account(id);
  @override
  Future<Account> createAccount(Map<String, dynamic> payload) {
    creates.add(payload);
    return createResult.future;
  }
  @override
  Future<Account> updateAccount(int id, Map<String, dynamic> payload) async {
    updates.add(payload);
    return _account(id);
  }
}

Account _account(int id) => Account.fromJson({
  'account_id': id, 'account_name': 'Account $id', 'account_type': 'REGULAR',
  'bank_name': 'Bank', 'bank_account_number': '00123',
  'initial_balance': '100.00', 'current_balance': '100.00',
  'status': id == 3 ? 'INACTIVE' : 'ACTIVE', 'created_at': null,
});
AccountPage _page(int id, int page, int last) => AccountPage(
  accounts: [_account(id)],
  pagination: AccountPagination(currentPage: page, perPage: 15, total: 16, lastPage: last),
);
AccountSummary _summary() => AccountSummary.fromJson({
  'total_balance': '100.00', 'active_total_balance': '100.00',
  'all_total_balance': '100.00', 'cash_balance': '0.00', 'bank_balance': '100.00',
  'accounts_count': 1, 'all_accounts_count': 1,
});
