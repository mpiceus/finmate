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
      await waitFor(t, find.text('Account Details'));
      final card = find.widgetWithText(AccountCard, name);
      await waitFor(t, card);
      final account = t.widget<AccountCard>(card).account;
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
      // Available balance is not exposed by AccountResource.
      // This script does not claim coverage of that separate assertion.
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
    final c = await startStApp(t);
    await login(t, StConfig.emailA, StConfig.passwordA);
    final token = c.read(appSessionProvider).token!;
    final suffix = DateTime.now().microsecondsSinceEpoch.toString();
    final id = await _createRegular(t, 'ST ACC006 $suffix', suffix);
    await _detailAction(t, 'Deactivate Account');
    await tapVisible(t, find.widgetWithText(FilledButton, 'Deactivate'));
    await waitFor(t, find.widgetWithText(FinMateActionButton, 'Reactivate Account'));
    expect((await _readAccount(id, token))['status'], 'INACTIVE');
    await _detailAction(t, 'Reactivate Account');
    await tapVisible(t, find.widgetWithText(FilledButton, 'Reactivate'));
    await waitFor(t, find.widgetWithText(FinMateActionButton, 'Deactivate Account'));
    final saved = await _readAccount(id, token);
    expect(saved['status'], 'ACTIVE');
    expect(num.parse(saved['current_balance'].toString()), 1000000);
    // Transaction selection usability remains a separate assertion.
  });
  testWidgets('TC-ST-ACC-004 protect CASH account', (t) async {
    final c = await startStApp(t);
    await login(t, StConfig.emailA, StConfig.passwordA);
    final token = c.read(appSessionProvider).token!;
    final response = await stGet('/accounts?type=CASH', token);
    expect(response.statusCode, 200);
    final accounts = response.data['data']['accounts'] as List;
    expect(accounts, hasLength(1));
    final cash = accounts.single as Map;
    final id = cash['account_id'] as int;
    await tapVisible(t, find.text('Accounts').hitTestable());
    await waitFor(t, find.byKey(const Key('accounts-list')));
    final scroll = find.descendant(of: find.byKey(const Key('accounts-list')), matching: find.byType(Scrollable)).first;
    // CASH may be on a later page after repeated fixture creation.
    final card = find.byWidgetPredicate((w) => w is AccountCard && w.account.id == id);
    for (var page = 0; page < 30 && card.evaluate().isEmpty; page++) {
      await t.pump(const Duration(milliseconds: 200));
      if (card.evaluate().isNotEmpty) break;
      final more = find.byKey(const Key('load-more-accounts'));
      if (more.evaluate().isEmpty) continue;
      await t.scrollUntilVisible(more, 300, scrollable: scroll, maxScrolls: 40);
      await tapVisible(t, more);
      await t.pumpAndSettle();
    }
    await t.scrollUntilVisible(card, -250, scrollable: scroll, maxScrolls: 40);
    await tapVisible(t, card);
    await waitFor(t, find.text('Protected Account'));
    await _detailAction(t, 'Edit Account');
    await waitFor(t, find.byKey(const Key('account-type-read-only')));
    expect(find.byKey(const Key('account-type-dropdown')), findsNothing);
    await tapVisible(t, find.descendant(of: find.byType(AccountsHeader), matching: find.byType(IconButton)));
    await waitFor(t, find.text('Protected Account'));
    final detailScroll = find.byType(Scrollable).first;
    await t.scrollUntilVisible(find.widgetWithText(FinMateActionButton, 'Edit Account'), 150, scrollable: detailScroll);
    await t.drag(detailScroll, const Offset(0, -500));
    await t.pumpAndSettle();
    expect(find.widgetWithText(FinMateActionButton, 'Deactivate Account'), findsNothing);
    final saved = await _readAccount(id, token);
    expect(saved['status'], 'ACTIVE');
    expect(saved['account_type'], 'CASH');
  });

  testWidgets('TC-ST-ACC-008 reject duplicate bank identity', (t) async {
    final c = await startStApp(t);
    await login(t, StConfig.emailA, StConfig.passwordA);
    final token = c.read(appSessionProvider).token!;
    final suffix = DateTime.now().microsecondsSinceEpoch.toString();
    final id = await _createRegular(t, 'ST ACC008 A $suffix', suffix);
    final before = await _readAccount(id, token);
    GoRouter.of(t.element(find.byType(AccountsHeader))).go('/accounts/new');
    await waitFor(t, find.byKey(const Key('account-type-dropdown')));
    await tapVisible(t, find.byKey(const Key('account-type-dropdown')));
    await tapVisible(t, find.text('Regular Bank Account').last);
    final values = ['ST ACC008 B $suffix', 'ST Bank', suffix, '1000000'];
    for (var i = 0; i < values.length; i++) {
      await _setField(t, i, values[i]);
    }
    await _submitForm(t, 'Add Account');
    await waitFor(t, find.byType(SnackBar));
    expect(find.byType(Form), findsOneWidget);
    final matches = await _matchingAccounts(token, suffix);
    expect(matches, hasLength(1));
    expect(matches.single['account_id'], id);
    expect(await _readAccount(id, token), before);
  });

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
    await waitFor(t, find.byType(SnackBar));
    expect(find.byType(Form), findsOneWidget);
    final after = await _readAccount(id, token);
    expect(after['initial_balance'], before['initial_balance']);
    expect(after['current_balance'], before['current_balance']);
  });

  testWidgets('TC-ST-ACC-005 deactivate and preserve transaction history', (t) async {
    final c = await startStApp(t);
    await login(t, StConfig.emailA, StConfig.passwordA);
    final token = c.read(appSessionProvider).token!;
    final suffix = DateTime.now().microsecondsSinceEpoch.toString();
    final id = await _createRegular(t, 'ST ACC005 $suffix', suffix);
    final txn = await _seedTransfer(token, id, suffix);
    final before = await _readAccount(id, token);
    await _detailAction(t, 'Deactivate Account');
    await tapVisible(t, find.widgetWithText(FilledButton, 'Deactivate'));
    await waitFor(t, find.widgetWithText(FinMateActionButton, 'Reactivate Account'));
    final after = await _readAccount(id, token);
    expect(after['status'], 'INACTIVE');
    expect(after['current_balance'], before['current_balance']);
    final history = await stGet('/transactions/$txn', token);
    expect(history.statusCode, 200);
    expect(history.data['data']['transaction']['transaction_id'], txn);
    final rejected = await _postTransfer(token, id, suffix);
    expect(rejected.statusCode, anyOf(409, 422));
    expect((await _readAccount(id, token))['current_balance'], before['current_balance']);
    // REC and SAV selection restrictions require separate UI coverage.
  });

}

Future<void> _setField(WidgetTester t, int index, String value) async {
  final scroll = find.descendant(of: find.byType(Form), matching: find.byType(Scrollable)).first;
  final label = ['Account Name', 'Bank Name', 'Account Number', 'Initial Balance'][index];
  final field = find.descendant(
    of: find.byWidgetPredicate((w) => w is AccountsFormField && w.label == label),
    matching: find.byType(TextFormField),
  );
  await t.scrollUntilVisible(field, index == 0 ? -150 : 150, scrollable: scroll);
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

Future<int> _createRegular(WidgetTester t, String name, String number) async {
  await tapVisible(t, find.text('Accounts').hitTestable());
  await waitFor(t, find.byKey(const Key('accounts-list')));
  final scroll = find.descendant(of: find.byKey(const Key('accounts-list')), matching: find.byType(Scrollable)).first;
  final add = find.widgetWithText(FinMateActionButton, '+ Add Account');
  await t.scrollUntilVisible(add, 250, scrollable: scroll, maxScrolls: 40);
  await tapVisible(t, add);
  await tapVisible(t, find.byKey(const Key('account-type-dropdown')));
  await tapVisible(t, find.text('Regular Bank Account').last);
  final values = [name, 'ST Bank', number, '1000000'];
  for (var i = 0; i < values.length; i++) {
    await _setField(t, i, values[i]);
  }
  await _submitForm(t, 'Add Account');
  final card = find.widgetWithText(AccountCard, name);
  await waitFor(t, card);
  return t.widget<AccountCard>(card).account.id;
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

Future<Response<dynamic>> _postTransfer(String token, int id, String suffix) async {
  final cashResponse = await stGet('/accounts?type=CASH', token);
  expect(cashResponse.statusCode, 200);
  final cash = (cashResponse.data['data']['accounts'] as List).single as Map;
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
      'destination_account_id': cash['account_id'],
      'transaction_type': 'TRANSFER',
      'amount': 100000,
      'transaction_date': DateTime.now().toIso8601String().split('T').first,
      'note': 'ST ACC fixture $suffix',
    });
  } finally {
    dio.close();
  }
}

Future<int> _seedTransfer(String token, int id, String suffix) async {
  final response = await _postTransfer(token, id, suffix);
  expect(response.statusCode, 201, reason: 'Transaction fixture setup');
  return response.data['data']['transaction']['transaction_id'] as int;
}
