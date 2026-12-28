import 'package:finmate_app/app/router.dart';
import 'package:finmate_app/core/formatting/formatters.dart';
import 'package:finmate_app/features/reports/data/models/report_models.dart';
import 'package:finmate_app/features/reports/data/reports_repository.dart';
import 'package:finmate_app/features/reports/presentation/widgets/analytics_widgets.dart';
import 'package:finmate_app/features/reports/presentation/providers/analytics_controller.dart';
import 'package:finmate_app/features/saving_goals/data/saving_goals_repository.dart';
import 'package:finmate_app/features/recurring/data/recurring_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'helpers/st_ui.dart';
import 'txn_system_test.dart' as txn;

// V1 local: unique users per case; API seeds only, report assertions use real UI.
ReportsRepository reports(txn.Fixture f) => f.c.read(reportsRepositoryProvider);
SavingGoalsRepository goals(txn.Fixture f) => f.c.read(savingGoalsRepositoryProvider);
Future<int> seed(txn.Fixture f, String type, int amount, {DateTime? date}) async {
  final x = await f.tx.createTransaction({
    'transaction_type': type, 'amount': '$amount', 'account_id': f.bank.id,
    'transaction_date': reportDate(date ?? f.today), 'note': f.tag,
    if (type == 'TRANSFER') 'destination_account_id': f.cash.id,
    if (type != 'TRANSFER') 'category_id': type == 'INCOME' ? f.income.id : f.expense.id,
  });
  return x.transaction.id;
}
Future<int> goal(txn.Fixture f) async {
  final g = await goals(f).createGoal({
    'name': f.tag, 'target_amount': '3000000', 'start_date': f.date,
    'deadline': reportDate(f.today.add(const Duration(days: 30))),
  });
  return g.id;
}
Future<void> reserve(txn.Fixture f, int id, int amount) async {
  await goals(f).contribute(id, {'account_id': f.bank.id, 'amount': '$amount', 'contribution_date': f.date});
}
Future<void> ready(WidgetTester t, txn.Fixture f) async {
  for (var i = 0; i < 200; i++) {
    await t.pump(const Duration(milliseconds: 100));
    final s = f.c.read(analyticsControllerProvider);
    if (!s.overview.isLoading && !s.cashFlow.isLoading &&
        !s.categories.isLoading && !s.goals.isLoading && !s.isRefreshing) {
      expect(s.overview.hasError, isFalse, reason: '${s.overview}');
      expect(s.cashFlow.hasError, isFalse, reason: '${s.cashFlow}');
      expect(s.categories.hasError, isFalse, reason: '${s.categories}');
      expect(s.goals.hasError, isFalse, reason: '${s.goals}');
      return;
    }
  }
  fail('Report sections did not finish loading');
}
Future<void> open(WidgetTester t, txn.Fixture f) async {
  f.c.read(routerProvider).go('/analytics');
  await waitFor(t, find.byType(FinancialOverviewCard));
  await ready(t,f);
  await pressReport(t, txn.key('period-daily'));
  await ready(t,f);
}
Future<void> reveal(WidgetTester t, Finder target) async {
  final list = find.byKey(const PageStorageKey('analytics-scroll'));
  await waitFor(t,list);
  final scroll = find.descendant(of:list, matching:find.byWidgetPredicate((w)=>w is Scrollable && w.axisDirection==AxisDirection.down)).first;
  await waitFor(t,scroll);
  final position = t.state<ScrollableState>(scroll).position;
  // Start from the top for every lookup, including period controls.
  position.jumpTo(position.minScrollExtent);
  await t.pump(const Duration(milliseconds: 250));
  for (var i = 0; i < 40; i++) {
    if (target.evaluate().isNotEmpty) {
      await t.ensureVisible(target);
      await t.pump(const Duration(milliseconds: 250));
      return;
    }
    final next = (position.pixels + 180).clamp(position.minScrollExtent, position.maxScrollExtent).toDouble();
    if (next == position.pixels) break;
    position.jumpTo(next);
    await t.pump(const Duration(milliseconds: 250));
  }
  fail('Report widget not found: $target');
}
Future<void> pressReport(WidgetTester t, Finder target) async {
  for (var attempt = 0; attempt < 3; attempt++) {
    await reveal(t,target);
    final visible = target.hitTestable();
    if (visible.evaluate().length == 1) {
      await t.tap(visible);
      await t.pump(const Duration(milliseconds: 250));
      return;
    }
  }
  fail('Report control not hit-testable: $target');
}
void money(String value, num expected) => expect(num.parse(value), expected);
Future<void> snapshot(WidgetTester t, num current, num reserved, num available) async {
  final card = find.byType(FinancialOverviewCard);
  await reveal(t, card);
  final data = t.widget<FinancialOverviewCard>(card).overview;
  money(data.totalCurrentBalance, current);
  money(data.totalReservedBalance, reserved);
  money(data.totalAvailableBalance, available);
  for (final value in [data.totalCurrentBalance, data.totalReservedBalance, data.totalAvailableBalance]) {
    expect(find.descendant(of: card, matching: find.text(FinMateFormatters.money(value))), findsWidgets);
  }
}
Future<void> flow(WidgetTester t, num income, num expense) async {
  final target = find.byType(CashFlowSummary);
  await reveal(t, target);
  final r = t.widget<CashFlowSummary>(target).report;
  money(r.totalIncome, income); money(r.totalExpense, expense); money(r.netCashFlow, income-expense);
  for (final v in [r.totalIncome, r.totalExpense, r.netCashFlow]) {
    expect(find.descendant(of: target, matching: find.text(FinMateFormatters.money(v))), findsWidgets);
  }
}
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('TC-ST-RPT-001 active balance and reservations', (t) async {
    final f = await txn.setup(t, 'RPT001', cashBalance: 2000000);
    final id = await goal(f); await reserve(f,id,1000000);
    final extra = await f.accounts.createAccount({'account_name': '${f.tag} inactive', 'account_type':'REGULAR','bank_name':'ST Bank','bank_account_number':DateTime.now().microsecondsSinceEpoch.toString(),'initial_balance':'500000'});
    await f.accounts.updateAccount(extra.id, {'status':'INACTIVE'});
    await open(t,f); await snapshot(t,12000000,1000000,11000000);
  });
  testWidgets('TC-ST-RPT-002 change period keeps snapshot', (t) async {
    final f = await txn.setup(t,'RPT002');
    await seed(f,'INCOME',1000000);
    await open(t,f); await snapshot(t,11000000,0,11000000);
    final original = f.c.read(analyticsControllerProvider).period.from;
    await pressReport(t,txn.key('previous-period')); await ready(t,f);
    expect(f.c.read(analyticsControllerProvider).period.from, original.subtract(const Duration(days:1)));
    await snapshot(t,11000000,0,11000000);
    await flow(t,0,0);
    await pressReport(t,txn.key('next-period')); await ready(t,f);
    expect(f.c.read(analyticsControllerProvider).period.from, original);
    await snapshot(t,11000000,0,11000000); await flow(t,1000000,0);
  });
  testWidgets('TC-ST-RPT-003 exclude transfer cancelled outside and future', (t) async {
    final f = await txn.setup(t,'RPT003');
    await seed(f,'INCOME',8000000); await seed(f,'EXPENSE',2000000);
    await seed(f,'TRANSFER',2000000);
    await seed(f,'INCOME',700000,date:f.today.subtract(const Duration(days:1)));
    await seed(f,'EXPENSE',300000,date:f.today.subtract(const Duration(days:1)));
    await f.tx.cancelTransaction(await seed(f,'EXPENSE',400000));
    // Future fixture is intentionally required; if V1 rejects it, classify setup separately.
    await seed(f,'EXPENSE',500000,date:f.today.add(const Duration(days:1)));
    await open(t,f); await flow(t,8000000,2000000);
  });
  testWidgets('TC-ST-RPT-004 negative net cash flow', (t) async {
    final f = await txn.setup(t,'RPT004');
    await seed(f,'INCOME',1000000); await seed(f,'EXPENSE',3000000);
    await open(t,f); await flow(t,1000000,3000000);
  });
  testWidgets('TC-ST-RPT-009 empty period', (t) async {
    final f = await txn.setup(t,'RPT009');
    await open(t,f); await flow(t,0,0);
    final chart = find.byType(IncomeExpenseChart);
    await reveal(t,chart);
    final points = t.widget<IncomeExpenseChart>(chart).points;
    expect(points,isNotEmpty);
    for(final p in points){money(p.income,0);money(p.expense,0);money(p.net,0);}
    final empty = find.text('No expense categories in this period.');
    await reveal(t,empty); expect(empty,findsOneWidget);
    final state = f.c.read(analyticsControllerProvider);
    money(state.categories.requireValue.totalAmount,0);
    expect(state.categories.requireValue.transactionCount,0);
  });
  testWidgets('TC-ST-RPT-012 inactive account retains history', (t) async {
    final f = await txn.setup(t,'RPT012');
    await seed(f,'INCOME',1000000); await seed(f,'EXPENSE',2000000);
    await f.accounts.updateAccount(f.bank.id,{'status':'INACTIVE'});
    await open(t,f); await snapshot(t,0,0,0); await flow(t,1000000,2000000);
  });
  testWidgets('TC-ST-RPT-015 completed goal progress', (t) async {
    final f = await txn.setup(t,'RPT015');
    final id = await goal(f); await reserve(f,id,3000000);
    await goals(f).complete(id,{'expenses':[{'account_id':f.bank.id,'category_id':f.expense.id,'amount':'3000000','transaction_date':f.date}]});
    await open(t,f);
    final target = find.byType(GoalProgressSection);
    await reveal(t,target);
    final g = t.widget<GoalProgressSection>(target).report.goals.singleWhere((x)=>x.id==id);
    expect(g.status,'COMPLETED'); money(g.progressPercentage,100); money(g.savedAmount,0);
    final detail = await goals(f).getSummary(id);
    money(detail.progressPercentage,100); money(detail.savedAmount,0);
    expect(find.descendant(of:target,matching:find.text('${g.progressPercentage}%')),findsOneWidget);
  });
  testWidgets('TC-ST-RPT-018 actual excludes unconfirmed recurring forecast', (t) async {
    final f = await txn.setup(t,'RPT018');
    final rec = f.c.read(recurringRepositoryProvider);
    Future<int> schedule(String name) async => (await rec.createSchedule({
      'name':'${f.tag} $name','account_id':f.bank.id,'category_id':f.expense.id,
      'transaction_type':'EXPENSE','amount':'500000','frequency':'MONTHLY','start_date':f.date,
    })).id;
    final confirmed = await schedule('confirmed');
    final pending = await schedule('pending');
    final due = (await rec.occurrences(scheduleId:confirmed,state:'DUE')).items.single;
    await rec.confirm(due.id,{});
    expect((await rec.occurrences(scheduleId:pending,state:'DUE')).items,isNotEmpty);
    await open(t,f); await flow(t,0,500000);
    final r = await reports(f).recurring();
    money(r.confirmedExpense,500000); expect(r.transactionCount,1); expect(r.dueCount,greaterThanOrEqualTo(1));
  });
}
