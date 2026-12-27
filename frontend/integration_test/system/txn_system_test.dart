import 'package:finmate_app/core/auth/app_session.dart';
import 'package:finmate_app/core/formatting/formatters.dart';
import 'package:finmate_app/features/accounts/data/accounts_repository.dart';
import 'package:finmate_app/features/accounts/data/models/account.dart';
import 'package:finmate_app/features/accounts/presentation/providers/accounts_controller.dart';
import 'package:finmate_app/features/budgets/data/budgets_repository.dart';
import 'package:finmate_app/features/categories/data/categories_repository.dart';
import 'package:finmate_app/features/categories/data/models/category.dart';
import 'package:finmate_app/features/home/presentation/screens/home_screen.dart';
import 'package:finmate_app/features/reports/data/reports_repository.dart';
import 'package:finmate_app/features/reports/data/models/report_models.dart';
import 'package:finmate_app/features/saving_goals/data/saving_goals_repository.dart';
import 'package:finmate_app/features/transactions/data/models/transaction.dart';
import 'package:finmate_app/features/transactions/data/models/transaction_filter.dart';
import 'package:finmate_app/features/transactions/data/transactions_repository.dart';
import 'package:finmate_app/features/transactions/presentation/providers/transactions_controller.dart';
import 'package:finmate_app/features/transactions/presentation/screens/transaction_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'helpers/st_app.dart';
import 'helpers/st_auth.dart';
import 'helpers/st_config.dart';
import 'helpers/st_ui.dart';
import 'helpers/st_api.dart';

// V1: isolated temporary users retained for evidence; no database reset.
// Main mutations use real UI; repositories only seed and verify fixtures.
class Fixture {
  Fixture(this.c, this.tag, this.bank, this.cash, this.income, this.expense);
  final ProviderContainer c;
  final String tag;
  final Account bank, cash;
  final Category income, expense;
  AccountsRepository get accounts => c.read(accountsRepositoryProvider);
  TransactionsRepository get tx => c.read(transactionsRepositoryProvider);
  DateTime get today => DateTime.now().toUtc().add(const Duration(hours: 7));
  String get date => reportDate(today);
  Future<List<Transaction>> rows() async =>
      (await tx.getTransactions(const TransactionFilter(), 1)).items;
  Future<void> balance(Account a, num expected) async =>
      expect(num.parse((await accounts.getAccount(a.id)).currentBalance), expected);
  Future<int> budget() async {
    final b = await c.read(budgetsRepositoryProvider).createBudget({
      'name': tag, 'limit_amount': '5000000', 'start_date': date,
      'end_date': reportDate(today.add(const Duration(days: 9))),
    });
    return b.id;
  }
  Future<void> spending(int budgetId, num amount, {num? daily}) async {
    final b = await c.read(budgetsRepositoryProvider).getSummary(budgetId);
    expect(num.parse(b.spentAmount), amount);
    if (daily != null) {
      expect(b.remainingBudgetDays, 10);
      expect(num.parse(b.effectiveBudget), 5000000);
      expect(num.parse(b.dailySpendingCapacity!), daily);
    }
    final r = await c.read(reportsRepositoryProvider).cashFlow(
      ReportPeriod(ReportPeriodKind.daily, today));
    expect(num.parse(r.totalExpense), amount);
  }
}

Future<Fixture> setup(WidgetTester t, String id,
    {int bankBalance = 10000000, int cashBalance = 0}) async {
  final c = await startStApp(t);
  final stamp = DateTime.now().microsecondsSinceEpoch;
  final tag = 'ST-TXN-$id-$stamp';
  final email = 'st.txn$id.$stamp@example.com';
  await submitRegister(t, email, StConfig.passwordA);
  try {
    await waitFor(t, find.byType(HomeScreen));
  } catch (_) {
    // Record visible registration feedback, without dumping input fields.
    final messages = t.widgetList<Text>(find.byType(Text))
        .map((w) => w.data ?? '')
        .where((v) => RegExp(r'error|failed|too many|try again|wait|already|invalid|unable|couldn', caseSensitive: false).hasMatch(v));
    print('ST TXN registration feedback: ${messages.join(" | ")}');
    rethrow;
  }
  final token = c.read(appSessionProvider).token!;
  final response = await stGet('/accounts?type=CASH', token);
  expect(response.statusCode, 200);
  final list = response.data['data']['accounts'] as List;
  expect(list, hasLength(1));
  final accounts = c.read(accountsRepositoryProvider);
  final cash = await accounts.updateAccount(list.single['account_id'] as int,
      {'initial_balance': cashBalance.toString()});
  final bank = await accounts.createAccount({
    'account_name': '$tag Bank', 'account_type': 'REGULAR',
    'bank_name': 'ST Bank', 'bank_account_number': stamp.toString(),
    'initial_balance': bankBalance.toString(),
  });
  final categories = c.read(categoriesRepositoryProvider);
  final income = await categories.createCategory({
    'category_name': '$tag income', 'category_type': 'INCOME',
  });
  final expense = await categories.createCategory({
    'category_name': '$tag expense', 'category_type': 'EXPENSE',
  });
  c.invalidate(accountLookupProvider);
  c.invalidate(transactionLookupsProvider);
  // ignore: avoid_print
  print('ST TXN fixture: $email; bank=${bank.id}; cash=${cash.id}');
  return Fixture(c, tag, bank, cash, income, expense);
}

Finder key(String value) => find.byKey(Key(value));
Finder get formScroll => find.descendant(
    of: key('transaction-form-scroll'), matching: find.byType(Scrollable)).first;

Future<void> reveal(WidgetTester t, Finder target) async {
  await t.scrollUntilVisible(target, 150, scrollable: formScroll, maxScrolls: 30);
}
Future<void> enter(WidgetTester t, String field, String value) async {
  final target = key(field);
  await reveal(t, target);
  await t.enterText(target, value);
  FocusManager.instance.primaryFocus?.unfocus();
  await t.pump();
}
Future<void> account(WidgetTester t, String field, Account a) async {
  final target = key('account-selector-$field');
  await reveal(t, target);
  final button = find.descendant(
    of: target, matching: find.byType(DropdownButton<int>));
  await waitFor(t, button);
  final ids = t.widget<DropdownButton<int>>(button).items!.map((e) => e.value).toList();
  expect(ids, contains(a.id), reason: 'Account picker $field options: $ids');
  await tapVisible(t, button);
  await t.pumpAndSettle();
  final item = find.byWidgetPredicate(
    (widget) => widget is DropdownMenuItem<int> && widget.value == a.id,
    description: 'dropdown account id ${a.id}',
  );
  // A one-item menu can position the item differently from the field.
  // Target the menu item's visible child rather than its wrapper.
  final child = find.descendant(of: item, matching: find.byType(Text)).hitTestable();
  await waitFor(t, child);
  await tapVisible(t, child.first);
  await t.pumpAndSettle();
  expect(t.widget<DropdownButton<int>>(button).value, a.id);
}
Future<void> category(WidgetTester t, Category a) async {
  final target = key('transaction-category-selector');
  await reveal(t, target);
  await tapVisible(t, target);
  await waitFor(t, key('category-search'));
  await t.enterText(key('category-search'), a.name);
  FocusManager.instance.primaryFocus?.unfocus();
  await t.pumpAndSettle();
  await tapVisible(t, key('category-node-${a.id}'));
}
Future<void> openList(WidgetTester t) async {
  if (key('add-transaction').hitTestable().evaluate().isEmpty) {
    final nav = find.bySemanticsLabel('Transactions').hitTestable();
    await waitFor(t, nav);
    await tapVisible(t, nav.first);
  }
  await waitFor(t, key('add-transaction'));
}
Future<void> form(WidgetTester t, Fixture f, String type, int amount,
    {Account? destination, String? note}) async {
  await openList(t);
  await tapVisible(t, key('add-transaction'));
  await waitFor(t, key('transaction-type-selector'));
  await tapVisible(t, find.text(type));
  await enter(t, 'transaction-amount', amount.toString());
  await account(t, type == 'Income' ? 'receiving-account' : 'source-account', f.bank);
  if (type == 'Transfer') {
    if (destination != null) await account(t, 'destination-account', destination);
  } else {
    await category(t, type == 'Income' ? f.income : f.expense);
  }
  await enter(t, 'transaction-note', note ?? f.tag);
}
Future<void> save(WidgetTester t, String label) async {
  final target = find.text(label);
  await reveal(t, target);
  await tapVisible(t, target);
}
Future<Transaction> created(WidgetTester t, Fixture f, String type, int amount,
    {Account? destination}) async {
  await form(t, f, type, amount, destination: destination);
  await save(t, 'Save $type');
  await waitFor(t, key('add-transaction'));
  final rows = await f.rows();
  final item = rows.singleWhere((x) => x.note == f.tag);
  expect(num.parse(item.amount), amount);
  expect(item.type.wireValue, type.toUpperCase());
  expect(item.accountId, f.bank.id);
  expect(item.categoryId, type == 'Transfer' ? null :
      (type == 'Income' ? f.income.id : f.expense.id));
  expect(item.destinationAccountId, destination?.id);
  await waitFor(t, key('transaction-${item.id}'));
  return item;
}
Future<void> detail(WidgetTester t, Transaction x) async {
  await tapVisible(t, key('transaction-${x.id}'));
  await waitFor(t, find.text('Edit Transaction'));
}
Future<void> edit(WidgetTester t) async {
  await tapVisible(t, find.text('Edit Transaction'));
  await waitFor(t, key('transaction-type-read-only'));
}
Future<void> cancel(WidgetTester t) async {
  await tapVisible(t, find.text('Cancel Transaction'));
  await waitFor(t, find.text('Cancel This Transaction?'));
  await tapVisible(t, find.descendant(
    of: find.byType(AlertDialog),
    matching: find.widgetWithText(FilledButton, 'Cancel Transaction'),
  ));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('TC-ST-TXN-001 income', (t) async {
    final f = await setup(t, '001');
    await created(t, f, 'Income', 8000000);
    await f.balance(f.bank, 18000000);
    expect(await f.rows(), hasLength(1));
  });
  testWidgets('TC-ST-TXN-002 expense and budget/report', (t) async {
    final f = await setup(t, '002');
    final b = await f.budget();
    await f.spending(b, 0);
    await created(t, f, 'Expense', 500000);
    await f.balance(f.bank, 9500000);
    await f.spending(b, 500000);
    expect(await f.rows(), hasLength(1));
  });
  testWidgets('TC-ST-TXN-003 internal transfer', (t) async {
    final f = await setup(t, '003', cashBalance: 2000000);
    await created(t, f, 'Transfer', 2000000, destination: f.cash);
    await f.balance(f.bank, 8000000);
    await f.balance(f.cash, 4000000);
    final r = await f.c.read(reportsRepositoryProvider).overview(
        ReportPeriod(ReportPeriodKind.daily, f.today));
    expect(num.parse(r.totalCurrentBalance), 12000000);
    expect(await f.rows(), hasLength(1));
  });
  testWidgets('TC-ST-TXN-006 reject overspending', (t) async {
    final f = await setup(t, '006');
    final b = await f.budget();
    await f.spending(b, 0);
    await form(t, f, 'Expense', 11000000);
    await save(t, 'Save Expense');
    await waitFor(t, key('transaction-form-error'));
    expect(f.c.read(transactionMutationProvider).isOutcomeUnknown, isFalse);
    await f.balance(f.bank, 10000000);
    expect(await f.rows(), isEmpty);
    await f.spending(b, 0);
  });
  testWidgets('TC-ST-TXN-007 reject same source and destination', (t) async {
    final f = await setup(t, '007');
    await form(t, f, 'Transfer', 100000);
    final picker = key('account-selector-destination-account');
    await reveal(t, picker);
    final dropdown = t.widget<DropdownButtonFormField<int>>(picker);
    // Inspect the actual selectable options, not a fake repository.
    final button = find.descendant(of: picker, matching: find.byType(DropdownButton<int>));
    expect(dropdown, isNotNull);
    expect(t.widget<DropdownButton<int>>(button).items!.map((x) => x.value),
        isNot(contains(f.bank.id)));
    await tapVisible(t, picker);
    await t.pumpAndSettle();
    expect(find.text(f.cash.name).hitTestable(), findsWidgets);
    await t.tapAt(const Offset(5, 5));
    await t.pumpAndSettle();
    await save(t, 'Save Transfer');
    await waitFor(t, find.text('Complete all required fields.'));
    await f.balance(f.bank, 10000000);
    await f.balance(f.cash, 0);
    expect(await f.rows(), isEmpty);
  });
  testWidgets('TC-ST-TXN-009 edit expense and budget/report', (t) async {
    final f = await setup(t, '009');
    final b = await f.budget();
    final x = await created(t, f, 'Expense', 500000);
    await f.spending(b, 500000, daily: 450000);
    await detail(t, x);
    await edit(t);
    await enter(t, 'transaction-amount', '800000');
    await save(t, 'Save Changes');
    await waitFor(t, find.text('Edit Transaction'));
    expect(num.parse((await f.tx.getTransaction(x.id)).amount), 800000);
    await f.balance(f.bank, 9200000);
    await f.spending(b, 800000, daily: 420000);
    expect(await f.rows(), hasLength(1));
  });
  testWidgets('TC-ST-TXN-011 move expense to CASH', (t) async {
    final f = await setup(t, '011', cashBalance: 2000000);
    final x = await created(t, f, 'Expense', 500000);
    // Prime the real account detail cache before editing; do not invalidate it.
    await f.c.read(accountDetailProvider(f.bank.id).future);
    await f.c.read(accountDetailProvider(f.cash.id).future);
    await detail(t, x);
    await edit(t);
    await account(t, 'source-account', f.cash);
    await save(t, 'Save Changes');
    await waitFor(t, find.text('Edit Transaction'));
    expect((await f.tx.getTransaction(x.id)).accountId, f.cash.id);
    await f.balance(f.bank, 10000000);
    await f.balance(f.cash, 1500000);
    expect(num.parse((await f.c.read(accountDetailProvider(f.bank.id).future)).currentBalance),
        10000000, reason: 'DEF-TXN-002: old account cache must refresh');
    expect(num.parse((await f.c.read(accountDetailProvider(f.cash.id).future)).currentBalance), 1500000);
  });
  testWidgets('TC-ST-TXN-015 cancel expense', (t) async {
    final f = await setup(t, '015');
    final b = await f.budget();
    final x = await created(t, f, 'Expense', 500000);
    await f.spending(b, 500000);
    await detail(t, x);
    await cancel(t);
    await waitFor(t, find.text('Transaction cancelled.'));
    expect((await f.tx.getTransaction(x.id)).isCancelled, isTrue);
    await f.balance(f.bank, 10000000);
    await f.spending(b, 0);
  });
  testWidgets('TC-ST-TXN-017 reject cancellation causing negative balance', (t) async {
    final f = await setup(t, '017', bankBalance: 2000000);
    final income = await created(t, f, 'Income', 5000000);
    await form(t, f, 'Expense', 6000000, note: '${f.tag} expense');
    await save(t, 'Save Expense');
    await waitFor(t, key('add-transaction'));
    await f.balance(f.bank, 1000000);
    await detail(t, income);
    await cancel(t);
    await waitFor(t, find.text('Couldn’t Cancel Transaction'));
    expect((await f.tx.getTransaction(income.id)).isCancelled, isFalse);
    await f.balance(f.bank, 1000000);
    expect(await f.rows(), hasLength(2));
  });
  testWidgets('TC-ST-TXN-027 reservation shortfall', (t) async {
    final f = await setup(t, '027');
    final goals = f.c.read(savingGoalsRepositoryProvider);
    final goal = await goals.createGoal({
      'name': f.tag, 'target_amount': '8000000', 'start_date': f.date,
    });
    await goals.contribute(goal.id, {
      'account_id': f.bank.id, 'amount': '6000000', 'contribution_date': f.date,
    });
    await form(t, f, 'Expense', 5000000);
    await save(t, 'Save Expense');
    await waitFor(t, find.text('Reservation Shortfall Warning'));
    expect(find.textContaining(FinMateFormatters.money('5000000')), findsWidgets);
    expect(find.textContaining(FinMateFormatters.money('6000000')), findsWidgets);
    expect(find.textContaining(FinMateFormatters.money('-1000000')), findsWidgets);
    await tapVisible(t, find.text('Done'));
    await waitFor(t, key('add-transaction'));
    await f.balance(f.bank, 5000000);
    final reservation = (await goals.getReservations()).singleWhere((x) => x.accountId == f.bank.id);
    expect(num.parse(reservation.currentBalance), 5000000);
    expect(num.parse(reservation.reservedBalance), 6000000);
    expect(num.parse(reservation.availableBalance), -1000000);
    expect(await f.rows(), hasLength(1));
  });
}
