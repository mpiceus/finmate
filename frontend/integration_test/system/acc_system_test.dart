import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/features/accounts/presentation/providers/accounts_controller.dart';
import 'package:dio/dio.dart';
import 'package:finmate_app/core/config/app_config.dart';
import 'package:go_router/go_router.dart';
import 'package:finmate_app/core/auth/app_session.dart';
import 'package:finmate_app/features/accounts/presentation/widgets/account_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/st_api.dart';
import 'helpers/st_app.dart';
import 'helpers/st_auth.dart';
import 'helpers/st_config.dart';
import 'helpers/st_ui.dart';

// V1: real UI and API. Created accounts are retained as test evidence.
// Unique names and bank numbers isolate repeated executions.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  for (final scenario in [
    (id: 'TC-ST-ACC-001', type: 'REGULAR', label: 'Regular Bank Account', input: '10000000', amount: 10000000),
    (id: 'TC-ST-ACC-007', type: 'SAVINGS', label: 'Savings Account', input: '5000000', amount: 5000000),
    (id: 'TC-ST-ACC-010', type: 'REGULAR', label: 'Regular Bank Account', input: '', amount: 0),
  ]) {
    testWidgets('${scenario.id} create account through UI', (t) async {
      final c = await startStApp(t);
      await login(t, StConfig.emailA, StConfig.passwordA);
      final token = c.read(appSessionProvider).token!;
      final suffix = DateTime.now().microsecondsSinceEpoch.toString();
      final name = 'ST ${scenario.id} $suffix';
      await tapVisible(t, find.text('Accounts').hitTestable());
      await waitFor(t, find.byKey(const Key('accounts-list')));
    await waitFor(t, find.byType(AccountCard));
      final add = find.widgetWithText(FinMateActionButton, '+ Add Account');
      final scroll = find.descendant(
        of: find.byKey(const Key('accounts-list')),
        matching: find.byType(Scrollable),
      ).first;
      await t.scrollUntilVisible(add, 250, scrollable: scroll, maxScrolls: 40);
      await tapVisible(t, add);
      await tapVisible(t, find.byKey(const Key('account-type-dropdown')));
      await tapVisible(t, find.text(scenario.label).last);
      final formScroll = find.descendant(
        of: find.byType(Form),
        matching: find.byType(Scrollable),
      ).first;
      final values = [name, 'ST Bank', suffix, scenario.input];
      for (var i = 0; i < values.length; i++) {
        await _setField(t, i, values[i]);
      }
      final submit = find.widgetWithText(FinMateActionButton, 'Add Account');
      await t.scrollUntilVisible(submit, 150, scrollable: formScroll);
      await tapVisible(t, submit);
      if (scenario.id == 'TC-ST-ACC-010') {
        final error = find.text('Enter a non-negative amount with up to 2 decimals.');
        for (var i = 0; i < 100; i++) {
          if (error.evaluate().isNotEmpty || find.text('Account Details').evaluate().isNotEmpty) break;
          await t.pump(const Duration(milliseconds: 100));
        }
        expect(error, findsNothing, reason: 'DEF-ACC-003: optional initial balance must accept empty input');
      }
      await waitFor(t, find.text('Account Details'));
      final card = find.widgetWithText(AccountCard, name);
      await waitFor(t, card);
      final account = t.widget<AccountCard>(card).account;
      expect(num.parse(account.currentBalance), scenario.amount);
      final response = await stGet('/accounts/${account.id}', token);
      expect(response.statusCode, 200);
      final saved = response.data['data']['account'] as Map;
      expect(saved['account_name'], name);
      expect(saved['account_type'], scenario.type);
      expect(saved['bank_name'], 'ST Bank');
      expect(saved['bank_account_number'], suffix);
      expect(num.parse(saved['initial_balance'].toString()), scenario.amount);
      expect(num.parse(saved['current_balance'].toString()), scenario.amount);
      expect(saved['status'], 'ACTIVE');
      final reservations = await stGet('/saving-goals/reservations', token);
      expect(reservations.statusCode, 200);
      final balance = (reservations.data['data']['accounts'] as List)
          .cast<Map>().singleWhere((row) => row['account_id'] == account.id);
      expect(num.parse(balance['reserved_balance'].toString()), 0);
      expect(num.parse(balance['available_balance'].toString()), scenario.amount);
    });
  }

  testWidgets('TC-ST-ACC-002 edit unused account', (t) async {
    final c = await startStApp(t);
    await login(t, StConfig.emailA, StConfig.passwordA);
    final token = c.read(appSessionProvider).token!;
    final suffix = DateTime.now().microsecondsSinceEpoch.toString();
    final name = 'ST ACC002 $suffix';
    final id = await _createRegular(t, name, suffix);
    await _detailAction(t, 'Edit Account');
    await waitFor(t, find.byKey(const Key('account-type-read-only')));
    expect(find.byKey(const Key('account-type-dropdown')), findsNothing);
    await _setField(t, 0, '$name edited');
    await _setField(t, 3, '2000000');
    await _submitForm(t, 'Save Changes');
    await waitFor(t, find.widgetWithText(AccountCard, '$name edited'));
    final saved = await _readAccount(id, token);
    expect(saved['account_name'], '$name edited');
    expect(saved['account_type'], 'REGULAR');
    expect(num.parse(saved['initial_balance'].toString()), 2000000);
    expect(num.parse(saved['current_balance'].toString()), 2000000);
  });

  testWidgets('TC-ST-ACC-006 reactivate account', (t) async {
    var c = await startStApp(t);
    await login(t, StConfig.emailA, StConfig.passwordA);
    var token = c.read(appSessionProvider).token!;
    final suffix = DateTime.now().microsecondsSinceEpoch.toString();
    final destination = await _createRegular(t, 'ST destination $suffix', 'D$suffix', balance: '0');
    var router = GoRouter.of(t.element(find.byType(AccountsHeader)));
    router.go('/accounts/new');
    final id = await _createRegular(t, 'ST ACC006 $suffix', suffix, alreadyOnForm: true);
    await _detailAction(t, 'Deactivate Account');
    await tapVisible(t, find.widgetWithText(FilledButton, 'Deactivate'));
    await waitFor(t, find.widgetWithText(FinMateActionButton, 'Reactivate Account'));
    expect((await _readAccount(id, token))['status'], 'INACTIVE');
    // Fixture setup ends here. Start a fresh UI session before the oracle.
    // No cache reset or session restart between the before/after status checks.
    await t.pumpWidget(const SizedBox.shrink());
    c = await startStApp(t);
    await login(t, StConfig.emailA, StConfig.passwordA);
    token = c.read(appSessionProvider).token!;
    await tapVisible(t, find.text('Accounts').hitTestable());
    await waitFor(t, find.byType(AccountsHeader));
    router = GoRouter.of(t.element(find.byType(AccountsHeader)));
    await _primePicker(t, router, id, destination, active: false);
    expect((await _readAccount(id, token))['status'], 'INACTIVE');
    router.go('/accounts/$id');
    final detailCard = find.widgetWithText(AccountCard, 'ST ACC006 $suffix');
    await _accWaitBounded(t, detailCard, 'Account detail for $id');
    debugPrint('ST ACC006 detail loaded for $id; API status INACTIVE');
    await _accStatusButton(t, 'Reactivate Account');
    await _accWaitBounded(t, find.widgetWithText(FilledButton, 'Reactivate'), 'Reactivate confirmation');
    await t.tap(find.widgetWithText(FilledButton, 'Reactivate').hitTestable());
    await t.pump();
    await _accWaitBounded(t, find.widgetWithText(FinMateActionButton, 'Deactivate Account'), 'Status action after reactivation');
    final saved = await _readAccount(id, token);
    expect(saved['status'], 'ACTIVE');
    expect(num.parse(saved['current_balance'].toString()), 1000000);
    router.go('/transactions/new');
    await waitFor(t, find.byKey(const Key('transaction-type-selector')));
    await tapVisible(t, find.text('Transfer'));
    final amount = find.byKey(const Key('transaction-amount'));
    await t.enterText(amount, '100000');
    FocusManager.instance.primaryFocus?.unfocus();
    await _chooseAccount(t, 'account-selector-source-account', id, 'ST ACC006 $suffix');
    await _chooseAccount(t, 'account-selector-destination-account', destination, 'ST destination $suffix');
    await _submitForm(t, 'Save Transfer');
    await waitFor(t, find.byType(AccountsHeader));
    for (var i = 0; i < 15; i++) {
      await t.pump(const Duration(seconds: 1));
      final saved = await _readAccount(id, token);
      if (num.parse(saved['current_balance'].toString()) == 900000) break;
    }
    expect(num.parse((await _readAccount(id, token))['current_balance'].toString()), 900000);
    expect(num.parse((await _readAccount(destination, token))['current_balance'].toString()), 100000);
  });
  // TC-ST-ACC-004: NOT RUN — Not Selected; retained in ST design.


  // TC-ST-ACC-008: NOT RUN — Not Selected; retained in ST design.


  testWidgets('TC-ST-ACC-003 reject initial balance edit after transaction', (t) async {
    final c = await startStApp(t);
    await login(t, StConfig.emailA, StConfig.passwordA);
    final token = c.read(appSessionProvider).token!;
    final suffix = DateTime.now().microsecondsSinceEpoch.toString();
    final id = await _createRegular(t, 'ST ACC003 $suffix', suffix);
    await _seedTransfer(token, id, suffix);
    final before = await _readAccount(id, token);
    expect(num.parse(before['current_balance'].toString()), 900000);
    await _detailAction(t, 'Edit Account');
    await waitFor(t, find.byKey(const Key('account-type-read-only')));
    await _setField(t, 3, '2000000');
    await _submitForm(t, 'Save Changes');
    await waitFor(t, find.text('Không thể sửa số dư ban đầu của tài khoản đã phát sinh giao dịch.'));
    expect(find.byType(Form), findsOneWidget);
    final after = await _readAccount(id, token);
    expect(after['initial_balance'], before['initial_balance']);
    expect(after['current_balance'], before['current_balance']);
  });

  testWidgets('TC-ST-ACC-005 deactivate and preserve transaction history', (t) async {
    var c = await startStApp(t);
    await login(t, StConfig.emailA, StConfig.passwordA);
    var token = c.read(appSessionProvider).token!;
    final suffix = DateTime.now().microsecondsSinceEpoch.toString();
    final destination = await _createRegular(t, 'ST destination $suffix', 'D$suffix', balance: '0');
    var router = GoRouter.of(t.element(find.byType(AccountsHeader)));
    router.go('/accounts/new');
    final id = await _createRegular(t, 'ST ACC005 $suffix', suffix, alreadyOnForm: true);
    final txn = await _seedTransfer(token, id, suffix, destination: destination);
    final before = await _readAccount(id, token);
    final historyBefore = await stGet('/transactions/$txn', token);
    expect(historyBefore.statusCode, 200);
    // Fixture setup ends here. Start a fresh UI session before the oracle.
    // No cache reset or session restart between the before/after status checks.
    await t.pumpWidget(const SizedBox.shrink());
    c = await startStApp(t);
    await login(t, StConfig.emailA, StConfig.passwordA);
    token = c.read(appSessionProvider).token!;
    await tapVisible(t, find.text('Accounts').hitTestable());
    await waitFor(t, find.byType(AccountsHeader));
    router = GoRouter.of(t.element(find.byType(AccountsHeader)));
    await _primePicker(t, router, id, destination, active: true);
    router.go('/accounts/$id');
    await waitFor(t, find.widgetWithText(FinMateActionButton, 'Deactivate Account'));
    await _detailAction(t, 'Deactivate Account');
    await tapVisible(t, find.widgetWithText(FilledButton, 'Deactivate'));
    await waitFor(t, find.widgetWithText(FinMateActionButton, 'Reactivate Account'));
    final after = await _readAccount(id, token);
    expect(after['status'], 'INACTIVE');
    expect(after['current_balance'], before['current_balance']);
    final history = await stGet('/transactions/$txn', token);
    expect(history.statusCode, 200);
    expect(history.data['data']['transaction']['transaction_id'], txn);
    expect(history.data['data']['transaction'], historyBefore.data['data']['transaction']);
    final rejected = await _postTransfer(token, id, suffix, destination);
    expect(rejected.statusCode, 422);
    expect((rejected.data['errors'] as Map).containsKey('account_id'), isTrue);
    expect((await _readAccount(id, token))['current_balance'], before['current_balance']);
    router.go('/transactions/new');
    await waitFor(t, find.byKey(const Key('transaction-type-selector')));
    await tapVisible(t, find.text('Transfer'));
    await _assertExcluded(t, 'account-selector-source-account', id, destination);
    await _assertExcluded(t, 'account-selector-destination-account', id, destination);
    router.go('/recurring/schedules/new');
    await _assertExcluded(t, 'account-selector-account', id, destination);
    final goal = await _createGoal(token, suffix);
    router.go('/goals/$goal/contribute');
    await _assertExcluded(t, 'goal-contribution-account-selector', id, destination);
  });

  testWidgets('TC-ST-ACC-009 latest filter wins with reordered real responses', (t) async {
    final c = await startStApp(t);
    await login(t, StConfig.emailA, StConfig.passwordA);
    final suffix = DateTime.now().microsecondsSinceEpoch.toString();
    await _createRegular(t, 'ST ACC009 $suffix', suffix);
    await _detailAction(t, 'Deactivate Account');
    await tapVisible(t, find.widgetWithText(FilledButton, 'Deactivate'));
    await waitFor(t, find.widgetWithText(FinMateActionButton, 'Reactivate Account'));
    GoRouter.of(t.element(find.byType(AccountsHeader))).go('/accounts');
    await waitFor(t, find.byType(AccountCard));
    final dio = c.read(dioProvider);
    Response<dynamic>? held;
    bool activeResponse = false;
    ResponseInterceptorHandler? heldHandler;
    final interceptor = InterceptorsWrapper(onResponse: (response, handler) {
      if (response.requestOptions.path == '/accounts' &&
          response.requestOptions.queryParameters['status'] == 'INACTIVE' &&
          held == null) {
        held = response;
        heldHandler = handler;
        return;
      }
      if (response.requestOptions.path == '/accounts' &&
          response.requestOptions.queryParameters['status'] == 'ACTIVE') {
        activeResponse = true;
      }
      handler.next(response);
    });
    dio.interceptors.add(interceptor);
    try {
      final inactive = find.widgetWithText(ChoiceChip, 'Inactive');
      final active = find.widgetWithText(ChoiceChip, 'Active');
      await t.ensureVisible(inactive);
      await t.tap(inactive);
      for (var i = 0; i < 300 && held == null; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(held, isNotNull, reason: 'Real INACTIVE response must be held');
      await t.tap(active);
      for (var i = 0; i < 300 && !activeResponse; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(activeResponse, isTrue, reason: 'ACTIVE response must arrive before releasing INACTIVE');
      await waitFor(t, find.byType(AccountCard));
      expect(c.read(accountsControllerProvider).accounts, isNotEmpty);
      heldHandler!.next(held!);
      heldHandler = null;
      await t.pump(const Duration(seconds: 1));
      await t.pumpAndSettle();
      expect(t.widget<ChoiceChip>(active).selected, isTrue);
      expect(find.byType(AccountsSkeleton), findsNothing);
      final state = c.read(accountsControllerProvider);
      expect(state.status, AccountsLoadStatus.success);
      expect(state.isLoadingMore, isFalse);
      expect(state.accounts.every((a) => a.isActive), isTrue);
      expect(t.widgetList<AccountCard>(find.byType(AccountCard)).every(
        (card) => card.account.isActive,
      ), isTrue);
    } finally {
      if (heldHandler != null) heldHandler!.next(held!);
      dio.interceptors.remove(interceptor);
    }
  });
}

Future<void> _setField(WidgetTester t, int index, String value) async {
  final scroll = find.descendant(of: find.byType(Form), matching: find.byType(Scrollable)).first;
  final label = ['Account Name', 'Bank Name', 'Account Number', 'Initial Balance'][index];
  final field = find.descendant(
    of: find.byWidgetPredicate((w) => w is AccountsFormField && w.label == label),
    matching: find.byType(TextFormField),
  );
  if (field.evaluate().isEmpty) {
    await t.scrollUntilVisible(field, 150, scrollable: scroll);
  }
  await t.ensureVisible(field);
  await t.enterText(field, value);
  FocusManager.instance.primaryFocus?.unfocus();
  await t.pump();
}

Future<void> _submitForm(WidgetTester t, String label) async {
  final scroll = find.descendant(of: find.byType(Form), matching: find.byType(Scrollable)).first;
  final button = find.widgetWithText(FinMateActionButton, label);
  await t.scrollUntilVisible(button, 150, scrollable: scroll);
  await tapVisible(t, button);
}

Future<int> _createRegular(WidgetTester t, String name, String number, {String balance = '1000000', bool alreadyOnForm = false}) async {
  if (!alreadyOnForm) {
  await tapVisible(t, find.text('Accounts').hitTestable());
  await waitFor(t, find.byKey(const Key('accounts-list')));
    await waitFor(t, find.byType(AccountCard));
  final scroll = find.descendant(of: find.byKey(const Key('accounts-list')), matching: find.byType(Scrollable)).first;
  final add = find.widgetWithText(FinMateActionButton, '+ Add Account');
  await t.scrollUntilVisible(add, 250, scrollable: scroll, maxScrolls: 40);
  await tapVisible(t, add);
  }
  await tapVisible(t, find.byKey(const Key('account-type-dropdown')));
  await tapVisible(t, find.text('Regular Bank Account').last);
  final values = [name, 'ST Bank', number, balance];
  for (var i = 0; i < values.length; i++) {
    await _setField(t, i, values[i]);
  }
  await _submitForm(t, 'Add Account');
  final card = find.widgetWithText(AccountCard, name);
  await waitFor(t, card);
  final id = t.widget<AccountCard>(card).account.id;
  debugPrint('ST ACC fixture account id: $id');
  return id;
}

Future<void> _detailAction(WidgetTester t, String label) async {
  final button = find.widgetWithText(FinMateActionButton, label);
  final scroll = find.byType(Scrollable).first;
  await t.scrollUntilVisible(button, 150, scrollable: scroll);
  await tapVisible(t, button);
}

Future<Map> _readAccount(int id, String token) async {
  final response = await stGet('/accounts/$id', token);
  expect(response.statusCode, 200);
  return response.data['data']['account'] as Map;
}

Future<List<Map>> _matchingAccounts(String token, String number) async {
  final matches = <Map>[];
  var page = 1;
  while (true) {
    final response = await stGet('/accounts?page=$page', token);
    expect(response.statusCode, 200);
    final data = response.data['data'] as Map;
    matches.addAll((data['accounts'] as List).cast<Map>().where(
      (a) => a['bank_name'] == 'ST Bank' && a['bank_account_number'] == number,
    ));
    if (page >= (data['pagination']['last_page'] as int)) return matches;
    page++;
  }
}

Future<Response<dynamic>> _postTransfer(String token, int id, String suffix, int destination) async {
  final dio = Dio(BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    validateStatus: (_) => true,
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 30),
  ));
  try {
    return await dio.post('/transactions', data: {
      'account_id': id,
      'destination_account_id': destination,
      'transaction_type': 'TRANSFER',
      'amount': 100000,
      'transaction_date': DateTime.now().toIso8601String().split('T').first,
      'note': 'ST ACC fixture $suffix',
    });
  } finally {
    dio.close();
  }
}

Future<int> _seedTransfer(String token, int id, String suffix, {int? destination}) async {
  final target = destination ?? await _createDestination(token, suffix);
  final response = await _postTransfer(token, id, suffix, target);
  expect(response.statusCode, 201, reason: 'Transaction fixture setup');
  return response.data['data']['transaction']['transaction_id'] as int;
}

Future<int> _cashId(String token) async {
  final matches = <Map>[];
  var page = 1;
  while (true) {
    final response = await stGet('/accounts?page=$page', token);
    expect(response.statusCode, 200);
    final data = response.data['data'] as Map;
    matches.addAll((data['accounts'] as List).cast<Map>().where(
      (a) => a['account_type'] == 'CASH',
    ));
    if (page >= (data['pagination']['last_page'] as int)) break;
    page++;
  }
  expect(matches, hasLength(1), reason: 'Exactly one CASH account per fixture user');
  return matches.single['account_id'] as int;
}

Future<int> _createDestination(String token, String suffix) async {
  final dio = Dio(BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    validateStatus: (_) => true,
  ));
  try {
    final response = await dio.post('/accounts', data: {
      'account_name': 'ST destination $suffix',
      'account_type': 'REGULAR',
      'bank_name': 'ST Bank',
      'bank_account_number': 'D$suffix',
      'initial_balance': 0,
    });
    expect(response.statusCode, 201, reason: 'Isolated transfer destination setup');
    final id = response.data['data']['account']['account_id'] as int;
    debugPrint('ST ACC destination fixture id: $id');
    return id;
  } finally {
    dio.close();
  }
}

Future<Finder> _accountPicker(WidgetTester t, String key) async {
  final finder = find.byKey(Key(key));
  await waitFor(t, find.byType(Scrollable));
  if (finder.evaluate().isEmpty) {
    await t.scrollUntilVisible(finder, 150, scrollable: find.byType(Scrollable).first, maxScrolls: 30);
  }
  await waitFor(t, finder);
  await t.ensureVisible(finder);
  return finder;
}

Future<void> _assertExcluded(WidgetTester t, String key, int excluded, int control) async {
  final finder = await _accountPicker(t, key);
  final dropdown = find.descendant(of: finder, matching: find.byType(DropdownButton<int>));
  final items = t.widget<DropdownButton<int>>(dropdown).items!;
  expect(items.map((item) => item.value), contains(control));
  expect(items.map((item) => item.value), isNot(contains(excluded)));
  await tapVisible(t, finder);
  await t.pumpAndSettle();
  await t.tapAt(const Offset(2, 2));
  await t.pumpAndSettle();
}

Future<void> _chooseAccount(WidgetTester t, String key, int id, String name) async {
  final finder = await _accountPicker(t, key);
  final dropdown = find.descendant(of: finder, matching: find.byType(DropdownButton<int>));
  expect(t.widget<DropdownButton<int>>(dropdown).items!.map((item) => item.value), contains(id));
  await tapVisible(t, finder);
  await t.pumpAndSettle();
  final option = find.text(name).last;
  if (option.evaluate().isEmpty || option.hitTestable().evaluate().isEmpty) {
    await t.scrollUntilVisible(option, 150, scrollable: find.byType(Scrollable).last, maxScrolls: 80);
  }
  await tapVisible(t, option);
  await t.pumpAndSettle();
}

Future<int> _createGoal(String token, String suffix) async {
  final dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl,
    headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    validateStatus: (_) => true));
  try {
    final response = await dio.post('/saving-goals', data: {
      'name': 'ST ACC005 goal $suffix',
      'target_amount': 3000000,
      'start_date': DateTime.now().toIso8601String().split('T').first,
    });
    expect(response.statusCode, 201);
    return response.data['data']['goal']['goal_id'] as int;
  } finally { dio.close(); }
}

Future<void> _primePicker(WidgetTester t, GoRouter router, int id, int control, {required bool active}) async {
  router.go('/transactions/new');
  await waitFor(t, find.byKey(const Key('transaction-type-selector')));
  await tapVisible(t, find.text('Transfer'));
  final finder = await _accountPicker(t, 'account-selector-source-account');
  final dropdown = find.descendant(of: finder, matching: find.byType(DropdownButton<int>));
  final ids = t.widget<DropdownButton<int>>(dropdown).items!.map((item) => item.value).toList();
  debugPrint('ST ACC picker before status change: $ids');
  expect(ids, contains(control), reason: 'Precondition: active control must be visible in fresh session');
  expect(ids.contains(id), active, reason: 'Precondition: picker must reflect initial status');
}

 // Bounded UI waits for the final ACC006 rerun; no product cache manipulation.
Future<void> _accWaitBounded(WidgetTester t, Finder finder, String stage) async {
  for (var i = 0; i < 100; i++) {
    if (finder.evaluate().isNotEmpty) return;
    await t.pump(const Duration(milliseconds: 100));
  }
  debugPrint('ST ACC006 timeout: $stage; visible text: ${t.widgetList<Text>(find.byType(Text)).map((w) => w.data).whereType<String>().take(30).toList()}');
  fail('ST ACC006 UI checkpoint: $stage');
}

Future<void> _accStatusButton(WidgetTester t, String label) async {
  final button = find.widgetWithText(FinMateActionButton, label);
  final scroll = find.byType(Scrollable).first;
  await _accWaitBounded(t, scroll, 'Account detail scroll');
  if (button.evaluate().isEmpty) {
    await t.scrollUntilVisible(button, 180, scrollable: scroll, maxScrolls: 12);
  }
  await t.ensureVisible(button);
  await t.pump(const Duration(milliseconds: 300));
  final target = button.hitTestable();
  await _accWaitBounded(t, target, label);
  await t.tap(target);
  await t.pump();
}
