import 'package:finmate_app/features/accounts/data/accounts_repository.dart';
import 'package:finmate_app/features/categories/data/categories_repository.dart';
import 'package:finmate_app/features/recurring/data/models/recurring_models.dart';
import 'package:finmate_app/features/recurring/data/recurring_repository.dart';
import 'package:finmate_app/features/recurring/presentation/screens/recurring_screens.dart';
import 'package:finmate_app/features/transactions/data/models/transaction_filter.dart';
import 'package:finmate_app/features/transactions/data/transactions_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'helpers/st_app.dart';
import 'helpers/st_auth.dart';
import 'helpers/st_config.dart';
import 'helpers/st_ui.dart';

RecurringRepository rec(ProviderContainer c) => c.read(recurringRepositoryProvider);
String day(DateTime d) => d.toIso8601String().split('T').first;
String today() => day(DateTime.now().toUtc().add(const Duration(hours: 7)));

Future<ProviderContainer> startRec(WidgetTester t) async {
  final c = await startStApp(t);
  await login(t, StConfig.emailA, StConfig.passwordA);
  return c;
}

Future<RecurringSchedule> seedRec(ProviderContainer c, String tc,
    {bool income = false, int balance = 2000000}) async {
  final stamp = DateTime.now().microsecondsSinceEpoch;
  final name = 'ST-REC-$tc-$stamp';
  final type = income ? 'INCOME' : 'EXPENSE';
  final account = await c.read(accountsRepositoryProvider).createAccount({
    'account_name': name, 'account_type': 'REGULAR',
    'initial_balance': '$balance', 'bank_name': 'ST Test Bank',
    'bank_account_number': '$stamp',
  });
  final category = await c.read(categoriesRepositoryProvider).createCategory({
    'category_name': name, 'category_type': type,
  });
  final schedule = await rec(c).createSchedule({
    'name': name, 'account_id': account.id, 'category_id': category.id,
    'transaction_type': type, 'amount': income ? '8000000' : '500000',
    'frequency': 'MONTHLY', 'start_date': today(),
  });
  // ignore: avoid_print
  print('ST REC fixture: $name; schedule ${schedule.id}; account ${account.id}');
  return schedule;
}

Future<RecurringOccurrence> due(ProviderContainer c, RecurringSchedule s) async {
  final page = await rec(c).occurrences(scheduleId: s.id, state: 'DUE');
  expect(page.pagination.total, 1);
  final o = page.items.single;
  expect(day(o.date), today());
  expect(o.status, RecurringOccurrenceStatus.pending);
  expect(o.transaction, isNull);
  return o;
}

Future<void> checkMoney(ProviderContainer c, RecurringSchedule s,
    int balance, int count) async {
  final a = await c.read(accountsRepositoryProvider).getAccount(s.accountId);
  expect(num.parse(a.currentBalance), balance);
  final tx = await c.read(transactionsRepositoryProvider)
      .getTransactions(TransactionFilter(accountId: s.accountId), 1);
  expect(tx.pagination.total, count);
}

Future<void> openRec(WidgetTester t) async {
  await tapVisible(t, find.bySemanticsLabel('Transactions').hitTestable());
  await tapVisible(t, find.text('Recurring'));
  await waitFor(t, find.text('Recurring Overview'));
}

Future<void> openDue(WidgetTester t, int id) async {
  await openRec(t);
  await tapVisible(t, find.text('Pending Occurrences'));
  await waitFor(t, find.byType(RecurringOccurrenceListScreen));
  final target = find.byKey(ValueKey('occurrence-$id'));
  for (var i = 0; i < 100 && target.evaluate().isEmpty; i++) {
    final more = find.text('Load more');
    if (more.evaluate().isEmpty) {
      await t.pump(const Duration(milliseconds: 200));
      continue;
    }
    await t.ensureVisible(more);
    await tapVisible(t, more);
    await t.pumpAndSettle();
  }
  await waitFor(t, target);
  await tapVisible(t, target);
  await waitFor(t, find.byType(RecurringOccurrenceDetailScreen));
  await tapVisible(t, find.text('Confirm Occurrence'));
  await waitFor(t, find.byType(RecurringConfirmationScreen));
  await waitFor(t, find.byKey(const Key('confirm-occurrence')));
}

Future<void> confirmUi(WidgetTester t) async {
  final button = find.byKey(const Key('confirm-occurrence'));
  await t.scrollUntilVisible(button, 180, scrollable: find.byType(Scrollable).last);
  await tapVisible(t, button);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('TC-ST-REC-003 - Due occurrence does not create a transaction', (t) async {
    final c = await startRec(t);
    final s = await seedRec(c, '003');
    final o = await due(c, s);
    await openDue(t, o.id);
    expect(find.byKey(const Key('confirm-occurrence')), findsOneWidget);
    await checkMoney(c, s, 2000000, 0);
    expect((await rec(c).occurrence(o.id)).status, RecurringOccurrenceStatus.pending);
  });

  for (final income in [true, false]) {
    final tc = income ? '004' : '005';
    testWidgets('TC-ST-REC-$tc - Confirm ${income ? 'income' : 'expense'}', (t) async {
      final c = await startRec(t);
      final s = await seedRec(c, tc, income: income);
      final o = await due(c, s);
      await checkMoney(c, s, 2000000, 0);
      await openDue(t, o.id);
      await confirmUi(t);
      await waitFor(t, find.text('View Linked Transaction'));
      final actual = await rec(c).occurrence(o.id);
      expect(actual.status, RecurringOccurrenceStatus.confirmed);
      expect(actual.transaction, isNotNull);
      expect(num.parse(actual.transaction!.amount), income ? 8000000 : 500000);
      expect(actual.transaction!.accountId, s.accountId);
      expect(actual.transaction!.categoryId, s.categoryId);
      await checkMoney(c, s, income ? 10000000 : 1500000, 1);
    });
  }

  testWidgets('TC-ST-REC-006 - Adjust amount at confirmation', (t) async {
    final c = await startRec(t);
    final s = await seedRec(c, '006');
    final o = await due(c, s);
    await openDue(t, o.id);
    await tapVisible(t, find.byKey(const Key('adjust-details')));
    final amount = find.byWidgetPredicate((w) => w is TextField && w.decoration?.labelText == 'Amount');
    await waitFor(t, amount);
    await t.ensureVisible(amount);
    await t.enterText(amount, '300000');
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pumpAndSettle();
    await confirmUi(t);
    await waitFor(t, find.text('View Linked Transaction'));
    final actual = await rec(c).occurrence(o.id);
    expect(actual.status, RecurringOccurrenceStatus.confirmed);
    expect(num.parse(actual.transaction!.amount), 300000);
    expect(num.parse((await rec(c).schedule(s.id)).amount), 500000);
    await checkMoney(c, s, 1700000, 1);
  });

  testWidgets('TC-ST-REC-007 - Insufficient funds preserves pending occurrence', (t) async {
    final c = await startRec(t);
    final s = await seedRec(c, '007', balance: 100000);
    final o = await due(c, s);
    await openDue(t, o.id);
    await confirmUi(t);
    await waitFor(t, find.text('Confirmation was not completed.'));
    final actual = await rec(c).occurrence(o.id);
    expect(actual.status, RecurringOccurrenceStatus.pending);
    expect(actual.transaction, isNull);
    await checkMoney(c, s, 100000, 0);
  });

  testWidgets('TC-ST-REC-008 - Repeated confirmation does not duplicate transaction', (t) async {
    final c = await startRec(t);
    final s = await seedRec(c, '008');
    final o = await due(c, s);
    await openDue(t, o.id);
    await confirmUi(t);
    await waitFor(t, find.text('View Linked Transaction'));
    final first = await rec(c).occurrence(o.id);
    expect(first.status, RecurringOccurrenceStatus.confirmed);
    // Real API replay after UI confirmation, not a second UI action.
    final repeated = await rec(c).confirm(o.id, {});
    expect(repeated.transaction.id, first.transaction!.id);
    await checkMoney(c, s, 1500000, 1);
  });
}
