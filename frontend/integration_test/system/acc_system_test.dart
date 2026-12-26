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
      final fields = find.byType(TextFormField);
      final formScroll = find.descendant(
        of: find.byType(Form),
        matching: find.byType(Scrollable),
      ).first;
      final values = [name, 'ST Bank', suffix, scenario.input];
      for (var i = 0; i < values.length; i++) {
        await t.scrollUntilVisible(fields.at(i), 150, scrollable: formScroll);
        await fillField(t, i, values[i]);
        FocusManager.instance.primaryFocus?.unfocus();
        await t.pump();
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
}
