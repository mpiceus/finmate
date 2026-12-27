import 'package:finmate_app/app/router.dart';
import 'package:finmate_app/features/budgets/data/budgets_repository.dart';
import 'package:finmate_app/features/budgets/data/models/budget.dart';
import 'package:finmate_app/features/budgets/presentation/providers/budgets_controller.dart';
import 'package:finmate_app/features/budgets/presentation/widgets/budget_widgets.dart';
import 'package:finmate_app/features/saving_goals/data/saving_goals_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'helpers/st_ui.dart';
import 'txn_system_test.dart' as txn;

Future<void> show(WidgetTester t, Finder target) async {
  final scroll = find.byType(Scrollable).first;
  if (target.evaluate().isEmpty) {
    await t.scrollUntilVisible(target, 150, scrollable: scroll, maxScrolls: 30);
  }
  await tapVisible(t, target);
}
Future<void> field(WidgetTester t, String key, String value) async {
  final f = txn.key(key);
  await t.ensureVisible(f);
  await t.enterText(f, value);
  FocusManager.instance.primaryFocus?.unfocus();
  await t.pumpAndSettle();
}
Future<void> date(WidgetTester t, String label, DateTime value) async {
  final wrapper = find.ancestor(of: find.text(label), matching: find.byType(BudgetLabeledField));
  await show(t, find.descendant(of: wrapper, matching: find.byType(InkWell)));
  await t.pumpAndSettle();
  await tapVisible(t, find.byIcon(Icons.edit_outlined));
  await t.pumpAndSettle();
  final input = find.descendant(of: find.byType(DatePickerDialog), matching: find.byType(TextField));
  final context = t.element(input);
  await t.enterText(input, MaterialLocalizations.of(context).formatCompactDate(value));
  await tapVisible(t, find.text('OK'));
  await t.pumpAndSettle();
}
BudgetsRepository repo(txn.Fixture f) => f.c.read(budgetsRepositoryProvider);
Future<void> list(WidgetTester t, txn.Fixture f) async {
  if (txn.key('add-budget').hitTestable().evaluate().isEmpty) {
    // Navigation only, all business mutations use the real UI.
    f.c.read(routerProvider).go('/budgets');
    await waitFor(t, txn.key('add-budget'));
  }
}
Future<void> createForm(WidgetTester t, txn.Fixture f, String name, {String limit = '5000000'}) async {
  await list(t, f);
  await tapVisible(t, txn.key('add-budget'));
  await waitFor(t, txn.key('budget-name'));
  await field(t, 'budget-name', name);
  await field(t, 'budget-limit', limit);
  await date(t, 'Start Date', f.today);
  await date(t, 'End Date', f.today.add(const Duration(days: 9)));
  final submit = find.widgetWithText(FilledButton, 'Create Budget');
  await t.scrollUntilVisible(submit, 150,
      scrollable: find.descendant(of: txn.key('budget-form-scroll'), matching: find.byType(Scrollable)).first, maxScrolls: 30);
  await t.pumpAndSettle();
  expect(submit.hitTestable(), findsOneWidget);
  expect(t.widget<FilledButton>(submit).onPressed, isNotNull);
  await tapVisible(t, submit.hitTestable());
}
Future<Budget> create(WidgetTester t, txn.Fixture f) async {
  await createForm(t, f, f.tag);
  await waitFor(t, txn.key('add-budget'));
  final page = await repo(f).getBudgets();
  final b = page.items.singleWhere((b) => b.name == f.tag);
  expect(num.parse(b.alertThreshold), 80);
  expect(page.pagination.total, 1);
  return b;
}
Future<void> detail(WidgetTester t, txn.Fixture f, Budget b) async {
  await list(t, f);
  await waitFor(t, txn.key('budget-card-${b.id}'));
  await tapVisible(t, txn.key('budget-card-${b.id}'));
  await waitFor(t, find.text('Budget Detail'));
  await waitFor(t, find.byType(BudgetAllocationBar));
}
Future<void> expense(WidgetTester t, txn.Fixture f, int amount) async {
  f.c.read(routerProvider).go('/transactions');
  await txn.created(t, f, 'Expense', amount);
  await f.balance(f.bank, 10000000 - amount);
}
Future<BudgetSummary> check(WidgetTester t, txn.Fixture f, Budget b, num spent, num limit, num usage, BudgetWarningStatus warning) async {
  final s = await repo(f).getSummary(b.id);
  expect(num.parse(s.spentAmount), spent);
  expect(num.parse(s.limitAmount), limit);
  expect(num.parse(s.remainingAmount), limit-spent);
  expect(num.parse(s.usagePercentage), usage);
  expect(s.warningStatus, warning);
  await detail(t, f, b);
  final bar = find.byType(BudgetAllocationBar);
  final expected = '${s.usagePercentage}% spent';
  await waitFor(t, find.descendant(of: bar, matching: find.text(expected)));
  expect(find.descendant(of: bar, matching: find.text(switch(warning) {
    BudgetWarningStatus.normal => 'On track',
    BudgetWarningStatus.warning => 'Warning',
    BudgetWarningStatus.exceeded => 'Exceeded',
  })), findsOneWidget);
  return s;
}
Future<void> edit(WidgetTester t) async {
  await show(t, find.text('Edit Budget'));
  await waitFor(t, txn.key('budget-name'));
}
Future<void> save(WidgetTester t) async {
  await show(t, find.text('Save Changes'));
  await waitFor(t, txn.key('add-budget'));
}
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('TC-ST-BUD-001 create and detail', (t) async {
    final f = await txn.setup(t, 'BUD001');
    final b = await create(t, f);
    await check(t,f,b,0,5000000,0,BudgetWarningStatus.normal);
    expect(t.takeException(), isNull);
    // Separate high-value fixture within this TC; no product changes.
    final large = await repo(f).createBudget({
      'name': '${f.tag} large', 'limit_amount': '9999999999999.99',
      'start_date': txnDate(f.today.add(const Duration(days:10))),
      'end_date': txnDate(f.today.add(const Duration(days:19))),
    });
    f.c.read(routerProvider).go('/budgets/${large.id}');
    await waitFor(t, find.text(large.name));
    await waitFor(t, find.byType(BudgetAllocationBar));
    print('BUD001 logical viewport: ${t.view.physicalSize / t.view.devicePixelRatio}');
    await t.pumpAndSettle();
    expect(t.takeException(), isNull, reason: 'DEF-BUD-005: detail must not overflow');
  });
  testWidgets('TC-ST-BUD-002 overlap', (t) async {
    final f = await txn.setup(t,'BUD002');
    final b = await create(t,f);
    await createForm(t,f,'${f.tag} overlap');
    await t.pumpAndSettle();
    final error = txn.key('budget-form-error');
    await t.scrollUntilVisible(error, -150, scrollable: find.descendant(of: txn.key('budget-form-scroll'), matching: find.byType(Scrollable)).first, maxScrolls: 30);
    await waitFor(t,error);
    expect(find.textContaining('conflicts with an existing active budget'), findsOneWidget);
    final page = await repo(f).getBudgets();
    expect(page.pagination.total,1);
    expect(page.items.single.id,b.id);
    await f.balance(f.bank,10000000);
  });
  testWidgets('TC-ST-BUD-004 spending and cache', (t) async {
    final f = await txn.setup(t,'BUD004');
    final b = await create(t,f);
    await check(t,f,b,0,5000000,0,BudgetWarningStatus.normal);
    final sub = f.c.listen(budgetSummaryProvider(b.id), (_, __) {});
    addTearDown(sub.close);
    await f.c.read(budgetSummaryProvider(b.id).future);
    await f.c.read(budgetsControllerProvider.notifier).changeFilter(BudgetStatus.inactive);
    expect(f.c.read(budgetsControllerProvider).items.any((x)=>x.id==b.id),isFalse);
    await expense(t,f,3000000);
    final actual = await repo(f).getSummary(b.id);
    expect(num.parse(actual.spentAmount),3000000);
    expect(num.parse(actual.remainingAmount),2000000);
    expect(num.parse(actual.usagePercentage),60);
    expect(actual.warningStatus,BudgetWarningStatus.normal);
    expect(num.parse((await f.c.read(budgetSummaryProvider(b.id).future)).spentAmount),3000000,
      reason:'DEF-BUD-006: retained summary outside list must refresh');
    await f.c.read(budgetsControllerProvider.notifier).changeFilter(BudgetStatus.active);
    await check(t,f,b,3000000,5000000,60,BudgetWarningStatus.normal);
  });
  for(final entry in [(id:'005',amount:4000000,usage:80,status:BudgetWarningStatus.warning),
    (id:'007',amount:5000000,usage:100,status:BudgetWarningStatus.exceeded),
    (id:'008',amount:6000000,usage:120,status:BudgetWarningStatus.exceeded)]) {
    testWidgets('TC-ST-BUD-${entry.id} spending threshold', (t) async {
      final f = await txn.setup(t,'BUD${entry.id}');
      final b = await create(t,f);
      await expense(t,f,entry.amount);
      await check(t,f,b,entry.amount,5000000,entry.usage,entry.status);
    });
  }
  testWidgets('TC-ST-BUD-009 edit limit', (t) async {
    final f = await txn.setup(t,'BUD009');
    final b = await create(t,f);
    await expense(t,f,1000000);
    final before = (await f.rows()).single;
    await detail(t,f,b);
    await edit(t);
    await field(t,'budget-name','${f.tag} edited');
    await field(t,'budget-limit','6000000');
    await save(t);
    expect((await repo(f).getBudget(b.id)).name,'${f.tag} edited');
    await check(t,f,b,1000000,6000000,16.66,BudgetWarningStatus.normal);
    await f.balance(f.bank,9000000);
    expect((await f.rows()).single.id,before.id);
    expect(num.parse((await f.rows()).single.amount),1000000);
  });
  testWidgets('TC-ST-BUD-010 edit period', (t) async {
    final f = await txn.setup(t,'BUD010');
    final b = await create(t,f);
    await expense(t,f,1000000);
    final before = (await f.rows()).single;
    await detail(t,f,b);
    await edit(t);
    await date(t,'Start Date',f.today.add(const Duration(days:1)));
    await save(t);
    expect(txnDate((await repo(f).getBudget(b.id)).startDate),txnDate(f.today.add(const Duration(days:1))));
    await check(t,f,b,0,5000000,0,BudgetWarningStatus.normal);
    await f.balance(f.bank,9000000);
    expect((await f.rows()).single.id,before.id);
  });
  testWidgets('TC-ST-BUD-011 deactivate', (t) async {
    final f = await txn.setup(t,'BUD011');
    final b = await create(t,f);
    await expense(t,f,1000000);
    final before = (await f.rows()).single;
    await detail(t,f,b);
    await show(t,find.text('Deactivate Budget'));
    await tapVisible(t,find.widgetWithText(FilledButton,'Confirm'));
    await waitFor(t,txn.key('add-budget'));
    expect((await repo(f).getBudget(b.id)).status,BudgetStatus.inactive);
    await tapVisible(t,find.widgetWithText(ChoiceChip,'Inactive'));
    await check(t,f,b,1000000,5000000,20,BudgetWarningStatus.normal);
    await f.balance(f.bank,9000000);
    expect((await f.rows()).single.id,before.id);
  });
  testWidgets('TC-ST-BUD-015 allocation shortfall', (t) async {
    final f = await txn.setup(t,'BUD015');
    final b = await create(t,f);
    final goal = await f.c.read(savingGoalsRepositoryProvider).createGoal({
      'name':f.tag,'target_amount':'2000000','start_date':f.date,
      'deadline':txnDate(f.today.add(const Duration(days:9))),
    });
    expect(goal.deadline, isNotNull, reason: 'Fixture must have a deadline');
    expect(txnDate(goal.deadline!), txnDate(f.today.add(const Duration(days:9))));
    expect(txnDate(goal.startDate), txnDate(f.today));
    final initial = await repo(f).getSummary(b.id);
    expect(num.parse(initial.totalGoalAllocation), 2000000,
        reason: 'Allocation before expense');
    await expense(t,f,4000000);
    final s = await check(t,f,b,4000000,5000000,80,BudgetWarningStatus.warning);
    expect(num.parse(s.totalGoalAllocation),2000000);
    expect(num.parse(s.effectiveBudget),3000000);
    expect(num.parse(s.remainingEffectiveBudget),-1000000);
    expect(s.remainingBudgetDays,10);
    expect(num.parse(s.dailySpendingCapacity!),-100000);
    expect(s.planningWarnings,isNotEmpty);
    final warnings = find.text('Planning Warnings');
    final detailScroll = find.descendant(
      of: find.byType(ListView).first, matching: find.byType(Scrollable)).first;
    await t.scrollUntilVisible(warnings, 200, scrollable: detailScroll,
      maxScrolls: 12, duration: const Duration(milliseconds: 100));
    await t.pumpAndSettle();
    expect(warnings.hitTestable(), findsOneWidget);
  });
}
String txnDate(DateTime d) => serializeBudgetDate(d);
