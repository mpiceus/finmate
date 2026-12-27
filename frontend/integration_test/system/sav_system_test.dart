import 'package:dio/dio.dart';
import 'package:finmate_app/features/auth/data/auth_repository.dart';
import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/core/auth/app_session.dart';
import 'package:finmate_app/features/accounts/data/accounts_repository.dart';
import 'package:finmate_app/features/accounts/presentation/providers/accounts_controller.dart';
import 'package:finmate_app/features/categories/data/categories_repository.dart';
import 'package:finmate_app/features/transactions/presentation/providers/transactions_controller.dart';
import 'helpers/st_app.dart';
import 'helpers/st_config.dart';
import 'helpers/st_auth.dart';
import 'package:finmate_app/app/router.dart';
import 'package:finmate_app/features/saving_goals/data/models/saving_goal.dart';
import 'package:finmate_app/features/saving_goals/data/saving_goals_repository.dart';
import 'package:finmate_app/features/saving_goals/presentation/providers/saving_goals_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'helpers/st_ui.dart';
import 'txn_system_test.dart' as txn;

Future<txn.Fixture> setupSav(WidgetTester t, String id,
    {int bankBalance = 10000000, int cashBalance = 0}) async {
  final c = await startStApp(t);
  final stamp = DateTime.now().microsecondsSinceEpoch;
  final tag = 'ST-SAV-$id-$stamp';
  const local = bool.fromEnvironment('ST_SAV_LOCAL');
  final email = local ? 'st.sav$id.$stamp@example.com' : const bool.fromEnvironment('ST_SAV_BATCH')
      ? 'finmate.st.${id.toLowerCase()}@example.com'
      : StConfig.emailA;
  // CI provisions a fresh database and user for each single-case job.
  c.read(dioProvider).interceptors.add(InterceptorsWrapper(
    onError: (error, handler) {
      // ignore: avoid_print
      print('ST SAV HTTP error: method=${error.requestOptions.method}; '
          'path=${error.requestOptions.uri.path}; '
          'status=${error.response?.statusCode}; type=${error.type}; '
          'causeType=${error.error.runtimeType}');
      handler.next(error);
    },
  ));
  if (local) {
    final token = await c.read(authRepositoryProvider).register(
      fullName: 'ST Temporary User', email: email,
      password: StConfig.passwordA, passwordConfirmation: StConfig.passwordA);
    await c.read(appSessionProvider).establish(token);
    await t.pumpAndSettle();
  } else {
    await login(t, email, StConfig.passwordA);
  }
  expect(c.read(appSessionProvider).isAuthenticated, isTrue);
  final accounts = c.read(accountsRepositoryProvider);
  final page = await accounts.getAccounts(filter: AccountsFilter.all, page: 1, perPage: 100);
  final existing = page.accounts.where((a) => a.isCash).toList();
  expect(existing, hasLength(1), reason: 'CI fixture must have exactly one automatic CASH account');
  final cash = await accounts.updateAccount(existing.single.id, {'initial_balance': cashBalance.toString()});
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
  print('ST SAV fixture: $email; bank=${bank.id}; cash=${cash.id}');
  return txn.Fixture(c, tag, bank, cash, income, expense);
}

SavingGoalsRepository repo(txn.Fixture f) => f.c.read(savingGoalsRepositoryProvider);
Future<void> reveal(WidgetTester t, Finder target) async {
  if (target.evaluate().isEmpty) {
    await t.scrollUntilVisible(target, 150, scrollable: find.byType(Scrollable).first, maxScrolls: 30);
  }
  await t.ensureVisible(target);
  await t.pump();
}
Future<void> press(WidgetTester t, Finder target) async {
  // Re-resolve after layout changes; lazy ListView children may be rebuilt.
  FocusManager.instance.primaryFocus?.unfocus();
  await t.pumpAndSettle();
  for (var attempt = 0; attempt < 4; attempt++) {
    await reveal(t,target);
    await t.pumpAndSettle();
    final visible = target.hitTestable();
    if (visible.evaluate().length == 1) {
      await t.tap(visible);
      await t.pump();
      return;
    }
  }
  fail('SAV action not hit-testable after scrolling: $target');
}
Future<void> fill(WidgetTester t, Finder target, String value) async {
  await reveal(t,target);
  await t.enterText(target,value);
  FocusManager.instance.primaryFocus?.unfocus();
  await t.pumpAndSettle();
}
Future<void> select(WidgetTester t, Finder field, int id) async {
  await reveal(t,field);
  final button = find.descendant(of: field, matching: find.byType(DropdownButton<int>));
  await waitFor(t,button);
  final ids = t.widget<DropdownButton<int>>(button).items!.map((e)=>e.value).toList();
  expect(ids,contains(id),reason:'SAV picker options: $ids');
  await press(t,button);
  await t.pumpAndSettle();
  final item = find.byWidgetPredicate((w)=>w is DropdownMenuItem<int> && w.value==id);
  final child = find.descendant(of:item, matching:find.byType(Text)).hitTestable();
  for (var i=0;i<30;i++) {
    if (child.evaluate().isNotEmpty) {
      await t.tap(child.first);
      await t.pumpAndSettle();
      expect(t.widget<DropdownButton<int>>(button).value,id);
      return;
    }
    await t.pump(const Duration(milliseconds:100));
  }
  fail('SAV dropdown text not hit-testable: id=$id; options=$ids; itemMatches=${item.evaluate().length}');

}
Future<SavingGoal> create(WidgetTester t, txn.Fixture f) async {
  f.c.read(routerProvider).go('/goals');
  await waitFor(t,txn.key('new-goal-action'));
  await press(t,txn.key('new-goal-action'));
  await waitFor(t,find.text('Goal Name'));
  await fill(t,find.byType(TextFormField).at(0),f.tag);
  await fill(t,find.byType(TextFormField).at(1),'3000000');
  await press(t,find.text('Save Goal'));
  await waitFor(t,txn.key('new-goal-action'));
  final g=(await repo(f).getGoals()).items.singleWhere((g)=>g.name==f.tag);
  expect(num.parse(g.targetAmount),3000000);
  expect(g.status,SavingGoalStatus.inProgress);
  await detail(t,f,g);
  return g;
}
Future<void> detail(WidgetTester t, txn.Fixture f, SavingGoal g) async {
  f.c.read(routerProvider).go('/goals');
  await waitFor(t,txn.key('new-goal-action'));
  await waitFor(t,find.text(g.name));
  await press(t,find.text(g.name));
  await waitFor(t,find.text('Goal Details'));
  expect(f.c.read(routerProvider).canPop(),isTrue,reason:'Goal detail must retain list route');
  await t.pumpAndSettle();
}
Future<void> contribute(WidgetTester t, txn.Fixture f, String amount) async {
  await press(t,find.text('Add Savings'));
  final field=txn.key('goal-contribution-account-selector');
  await waitFor(t,field);
  await select(t,field,f.bank.id);
  await fill(t,find.byType(TextFormField).first,amount);
  await press(t,find.widgetWithText(FilledButton,'Reserve for Goal'));
}
Future<void> check(txn.Fixture f, SavingGoal g, num saved, num reserved, num current) async {
  final s=await repo(f).getSummary(g.id);
  expect(num.parse(s.savedAmount),saved);
  final a=(await repo(f).getReservations()).singleWhere((a)=>a.accountId==f.bank.id);
  expect(num.parse(a.currentBalance),current);
  expect(num.parse(a.reservedBalance),reserved);
  expect(num.parse(a.availableBalance),current-reserved);
  await f.balance(f.bank,current);
}
Future<void> rejected(WidgetTester t, txn.Fixture f) async {
  for(var i=0;i<650;i++){
    await t.pump(const Duration(milliseconds:100));
    if(f.c.read(goalMutationProvider).error!=null) break;
  }
  final state=f.c.read(goalMutationProvider);
  expect(state.error,isNotNull);
  expect(state.isOutcomeUnknown,isFalse);
  final message=find.text(state.error.toString());
  await reveal(t,message);
  expect(message.hitTestable(),findsOneWidget);
}
void main(){
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('TC-ST-SAV-001 create goal',(t) async {
    final f=await setupSav(t,'SAV001');
    final g=await create(t,f);
    await check(f,g,0,0,10000000);
    expect(await f.rows(),isEmpty);
  });
  testWidgets('TC-ST-SAV-005 reject target below saved',(t) async {
    final f=await setupSav(t,'SAV005');
    final g=await create(t,f);
    await contribute(t,f,'1000000');
    await waitFor(t,find.text('Goal Details'));
    await check(f,g,1000000,1000000,10000000);
    await press(t,find.text('Edit'));
    await waitFor(t,find.text('Target Amount'));
    await fill(t,find.byType(TextFormField).at(1),'500000');
    await press(t,find.text('Save Goal'));
    await rejected(t,f);
    expect(num.parse((await repo(f).getGoal(g.id)).targetAmount),3000000);
    await check(f,g,1000000,1000000,10000000);
    expect(await repo(f).getContributions(g.id),hasLength(1));
    expect(await f.rows(),isEmpty);
  });
  testWidgets('TC-ST-SAV-007 reserve funds',(t) async {
    final f=await setupSav(t,'SAV007');
    final g=await create(t,f);
    await contribute(t,f,'1000000');
    await waitFor(t,find.text('Goal Details'));
    await check(f,g,1000000,1000000,10000000);
    final s=await repo(f).getSummary(g.id);
    expect(num.parse(s.progressPercentage),33.33);
    await waitFor(t,find.textContaining('${s.progressPercentage}%'));
    expect(await repo(f).getContributions(g.id),hasLength(1));
    expect(await f.rows(),isEmpty);
  });
  testWidgets('TC-ST-SAV-009 reject insufficient available funds',(t) async {
    final f=await setupSav(t,'SAV009',bankBalance:1000000);
    final g=await create(t,f);
    await contribute(t,f,'1000000.01');
    await rejected(t,f);
    await check(f,g,0,0,1000000);
    expect(await repo(f).getContributions(g.id),isEmpty);
    expect(await f.rows(),isEmpty);
  });
  testWidgets('TC-ST-SAV-012 partial release',(t) async {
    final f=await setupSav(t,'SAV012');
    final g=await create(t,f);
    await contribute(t,f,'1000000');
    await waitFor(t,find.text('Goal Details'));
    await check(f,g,1000000,1000000,10000000);
    final original=(await repo(f).getContributions(g.id)).single;
    await press(t,find.text('Release'));
    final dialog=find.byType(AlertDialog);
    await waitFor(t,dialog);
    await fill(t,find.descendant(of:dialog,matching:find.byType(TextField)),'400000');
    await tapVisible(t,find.descendant(of:dialog,matching:find.text('Release')));
    await waitFor(t,find.text('Released Reserved Funds'));
    await check(f,g,600000,600000,10000000);
    final history=await repo(f).getContributions(g.id);
    expect(history,hasLength(2));
    final release=history.singleWhere((e)=>e.isRelease);
    expect(release.sourceContributionId,original.id);
    expect(num.parse(release.amount),400000);
    expect(await f.rows(),isEmpty);
  });
  testWidgets('TC-ST-SAV-016 block premature completion',(t) async {
    final f=await setupSav(t,'SAV016');
    final g=await create(t,f);
    await contribute(t,f,'1000000');
    await waitFor(t,find.text('Goal Details'));
    await waitFor(t,find.textContaining('33.33%'));
    expect(find.text('Complete'),findsNothing);
    // Exercise the completion route guard as well as normal UI navigation.
    f.c.read(routerProvider).push('/goals/${g.id}/complete');
    await waitFor(t,find.text('Review & Complete'));
    await press(t,find.text('Review & Complete'));
    await waitFor(t,find.text('The goal must reach its target before completion.'));
    expect((await repo(f).getGoal(g.id)).status,SavingGoalStatus.inProgress);
    await check(f,g,1000000,1000000,10000000);
    expect(await f.rows(),isEmpty);
  });
  testWidgets('TC-ST-SAV-017 complete and create expense',(t) async {
    final f=await setupSav(t,'SAV017');
    final g=await create(t,f);
    await contribute(t,f,'3000000');
    await waitFor(t,find.text('Complete'));
    await check(f,g,3000000,3000000,10000000);
    await press(t,find.text('Complete'));
    await waitFor(t,find.byType(DropdownButtonFormField<int>));
    await select(t,find.byType(DropdownButtonFormField<int>).at(0),f.bank.id);
    await select(t,find.byType(DropdownButtonFormField<int>).at(1),f.expense.id);
    await fill(t,find.byType(TextFormField).first,'3000000');
    await press(t,find.text('Review & Complete'));
    await waitFor(t,find.text('Complete this goal?'));
    await tapVisible(t,find.descendant(of:find.byType(AlertDialog),matching:find.text('Complete')));
    await waitFor(t,find.text('Goal Details'));
    expect((await repo(f).getGoal(g.id)).status.wireValue,'COMPLETED');
    await check(f,g,0,0,7000000);
    expect(num.parse((await repo(f).getSummary(g.id)).progressPercentage),100);
    final x=(await f.rows()).single;
    expect(x.type.wireValue,'EXPENSE');
    expect(num.parse(x.amount),3000000);
    expect(x.accountId,f.bank.id);
    expect(x.categoryId,f.expense.id);
  });
  testWidgets('TC-ST-SAV-023 cancel and release funds',(t) async {
    final f=await setupSav(t,'SAV023',cashBalance:2000000);
    final g=await create(t,f);
    await contribute(t,f,'1000000');
    await waitFor(t,find.text('Goal Details'));
    await press(t,find.text('Add Savings'));
    final field=txn.key('goal-contribution-account-selector');
    await waitFor(t,field);
    final reservations = await repo(f).getReservations();
    print('SAV reservations before second contribution: ${reservations.map((a)=>'${a.accountId}:${a.availableBalance}').join(",")}');
    expect(reservations.map((a)=>a.accountId),contains(f.cash.id),reason:'CASH missing from reservation API');
    await select(t,field,f.cash.id);
    await fill(t,find.byType(TextFormField).first,'500000');
    await press(t,find.widgetWithText(FilledButton,'Reserve for Goal'));
    await waitFor(t,find.text('Goal Details'));
    await check(f,g,1500000,1000000,10000000);
    await press(t,find.text('Cancel Goal'));
    await waitFor(t,find.text('Cancel Goal?'));
    await tapVisible(t,find.descendant(of:find.byType(AlertDialog),matching:find.text('Cancel Goal')));
    await waitFor(t,txn.key('new-goal-action'));
    expect((await repo(f).getGoal(g.id)).status.wireValue,'CANCELLED');
    final accounts=await repo(f).getReservations();
    for(final id in [f.bank.id,f.cash.id]){
      final a=accounts.singleWhere((a)=>a.accountId==id);
      expect(num.parse(a.reservedBalance),0);
      expect(num.parse(a.availableBalance),num.parse(a.currentBalance));
    }
    await f.balance(f.bank,10000000);
    await f.balance(f.cash,2000000);
    expect((await repo(f).getContributions(g.id)).length,greaterThanOrEqualTo(2));
    expect(await f.rows(),isEmpty);
  });
}
