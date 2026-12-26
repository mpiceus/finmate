import 'dart:async';

import 'package:dio/dio.dart';
import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/core/network/api_exception.dart';
import 'package:finmate_app/core/theme/finmate_theme.dart';
import 'package:finmate_app/features/budgets/data/budgets_repository.dart';
import 'package:finmate_app/features/budgets/data/models/budget.dart';
import 'package:finmate_app/features/budgets/data/models/budget_page.dart';
import 'package:finmate_app/features/budgets/presentation/providers/budgets_controller.dart';
import 'package:finmate_app/features/budgets/presentation/screens/financial_planning_screen.dart';
import 'package:finmate_app/features/budgets/presentation/widgets/budget_widgets.dart';
import 'package:finmate_app/features/budgets/presentation/screens/budget_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:finmate_app/features/home/presentation/providers/home_controller.dart';

import 'package:finmate_app/features/budgets/presentation/screens/budget_detail_screen.dart';

import 'package:finmate_app/core/formatting/formatters.dart';
import 'package:finmate_app/features/budgets/presentation/screens/budgets_screen.dart';

import 'package:finmate_app/features/transactions/data/transactions_repository.dart';
import 'package:finmate_app/features/transactions/presentation/providers/transactions_controller.dart';

import 'package:finmate_app/features/saving_goals/data/models/saving_goal.dart';
import 'package:finmate_app/features/saving_goals/presentation/providers/saving_goals_controller.dart';

void main() {
  group('BUD timezone characterization',(){
    test('TC-UT-BUD-034 device versus Vietnam calendar day',(){
      final now=DateTime.now();
      final vn=now.toUtc().add(const Duration(hours:7));
      final localDate=serializeBudgetDate(now);
      final vnDate=serializeBudgetDate(vn);
      final end=localDate.compareTo(vnDate)<0?localDate:vnDate;
      final budget=Budget.fromJson(_budgetJson(id:7)..['start_date']=end..['end_date']=end);
      final expected=vnDate.compareTo(end)>0;
      print('OBSERVED UT034: local=$localDate VN=$vnDate ended=${budget.hasEnded} VN expected=$expected');
      if(localDate==vnDate){
        markTestSkipped('No calendar-day difference at execution; rerun at UTC 17:00–23:59 with TZ=UTC');
        return;
      }
      expect(budget.hasEnded,expected);
    });
    test('TC-IT-BUD-185 Home chooses Vietnam current period',() async {
      final now=DateTime.now();
      final local=serializeBudgetDate(now);
      final vn=serializeBudgetDate(now.toUtc().add(const Duration(hours:7)));
      if(local==vn){
        markTestSkipped('No calendar-day difference at execution; rerun at UTC 17:00–23:59 with TZ=UTC');
        return;
      }
      final repo=_FakeRepository(pages:{1:_page([
        Budget.fromJson(_budgetJson(id:7)..['start_date']=local..['end_date']=local),
        Budget.fromJson(_budgetJson(id:8)..['start_date']=vn..['end_date']=vn)
      ],1,1)});
      final c=ProviderContainer(overrides:[budgetsRepositoryProvider.overrideWithValue(repo),apiClientProvider.overrideWithValue(_client((o)=>{'data':{}}))]);
      addTearDown(c.dispose);
      await c.read(homeControllerProvider.notifier).load();
      expect(c.read(homeControllerProvider).budget.asData?.value?.id,8);
    });
  });

  test('TC-IT-BUD-184 Home finds current budget beyond first page', () async {
    final repo=_HomeBudgetRepository();
    final client=_client((o)=>{'data':{}});
    final c=ProviderContainer(overrides:[budgetsRepositoryProvider.overrideWithValue(repo),apiClientProvider.overrideWithValue(client)]);
    addTearDown(c.dispose);
    await c.read(homeControllerProvider.notifier).load();
    expect(repo.requestedPages.first,1);
    expect(c.read(homeControllerProvider).budget.asData?.value?.id,101);
  });

  group('BUD saving goal refresh integration',(){
    for(final id in ['180','181']){
      test('TC-IT-BUD-$id goal mutation refreshes allocation',() async {
        final repo=_GoalBudgetRepository();
        final requests=<RequestOptions>[];
        final original=<String,dynamic>{
          'goal_id':9,'name':'Trip','target_amount':'100000.00',
          'start_date':'2026-11-01','deadline':'2026-11-30','status':'IN_PROGRESS',
          'summary':{'saved_amount':'0.00','remaining_amount':'100000.00','progress_percentage':'0.00','target_reached':false,'remaining_days':10,'required_daily_saving':'10000.00','planning_status':'ON_TRACK','budget_allocations':[]}
        };
        final client=_client((o){
          requests.add(o);
          if(o.method=='POST'||o.method=='PATCH'){
            repo.allocation='200.00';
            return {'data':{'goal':{...original,'target_amount':'200000.00'}}};
          }
          return {'data':{'goals':[],'pagination':_pagination()}};
        });
        final c=ProviderContainer(overrides:[budgetsRepositoryProvider.overrideWithValue(repo),apiClientProvider.overrideWithValue(client)]);
        addTearDown(c.dispose);
        await c.read(budgetsControllerProvider.notifier).load();
        final sub=c.listen(budgetSummaryProvider(7),(_,__) {});
        addTearDown(sub.close);
        expect((await c.read(budgetSummaryProvider(7).future)).totalGoalAllocation,'100.00');
        final m=c.read(goalMutationProvider.notifier);
        m.setGoalDraft(SavingGoalDraft.fromGoal(SavingGoal.fromJson(original)).copyWith(targetAmount:'200000.00'));
        final result=id=='180'?await m.create():await m.update(SavingGoal.fromJson(original));
        expect(result,isNotNull);
        await Future<void>.delayed(const Duration(milliseconds:100));
        final mutation=requests.singleWhere((o)=>o.method==(id=='180'?'POST':'PATCH'));
        expect(mutation.path,id=='180'?'/saving-goals':'/saving-goals/9');
        expect((mutation.data as Map)['target_amount'],'200000.00');
        expect(repo.listCalls,greaterThanOrEqualTo(2));
        expect((await c.read(budgetSummaryProvider(7).future)).totalGoalAllocation,'200.00');
      });
    }
  });

  group('BUD expense refresh integration',(){
    for(final id in ['177','179']){
      test('TC-IT-BUD-$id expense refreshes watched budget',() async {
        final repo=_ExpenseBudgetRepository(id=='177');
        final requests=<RequestOptions>[];
        final client=_client((o){
          requests.add(o);
          if(o.method=='POST' && o.path=='/transactions'){
            repo.spent='1350.00';
            return {'data':{'transaction':{'transaction_id':9,'account_id':1,'category_id':2,'transaction_type':'EXPENSE','amount':'100.00','transaction_date':'2026-11-20T00:00:00Z','status':'COMPLETED'}}};
          }
          return {'data':{'items':[],'transactions':[],'accounts':[],'pagination':_pagination()}};
        });
        final c=ProviderContainer(overrides:[budgetsRepositoryProvider.overrideWithValue(repo),apiClientProvider.overrideWithValue(client)]);
        addTearDown(c.dispose);
        await c.read(budgetsControllerProvider.notifier).load();
        final sub=c.listen(budgetSummaryProvider(7),(_,__) {});
        addTearDown(sub.close);
        final detail=c.listen(budgetDetailProvider(7),(_,__) {});
        addTearDown(detail.close);
        expect((await c.read(budgetSummaryProvider(7).future)).spentAmount,'1250.00');
        await c.read(budgetDetailProvider(7).future);
        final m=c.read(transactionMutationProvider.notifier);
        m.updateDraft(TransactionDraft(amount:'100.00',accountId:1,categoryId:2,date:DateTime(2026,11,20)));
        expect(await m.create(),isNotNull);
        await Future<void>.delayed(const Duration(milliseconds:100));
        expect(requests.where((o)=>o.method=='POST' && o.path=='/transactions').length,1);
        expect(repo.listCalls,greaterThanOrEqualTo(2));
        expect((await c.read(budgetSummaryProvider(7).future)).spentAmount,'1350.00');
        expect((await c.read(budgetDetailProvider(7).future)).summary!.spentAmount,'1350.00');
      });
    }
  });


  group('BUD additional mutation and navigation', () {
    testWidgets('TC-IT-BUD-138 conflict retains form', (tester) async {
      final repo = _RetryBudgetRepository(conflict:true);
      await tester.binding.setSurfaceSize(const Size(600,1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(ProviderScope(overrides:[budgetsRepositoryProvider.overrideWithValue(repo)],
        child:MaterialApp(theme:FinMateTheme.light(),home:const BudgetFormScreen())));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('budget-name')),'December Plan');
      await tester.enterText(find.byKey(const Key('budget-limit')),'5000000');
      await tester.ensureVisible(find.text('This Month'));
      await tester.tap(find.text('This Month'));
      await tester.pump();
      final submit=find.text('Create Budget').last;
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(repo.payloads.single['name'],'December Plan');
      expect(find.textContaining('This period conflicts'),findsOneWidget);
      expect(tester.widget<TextFormField>(find.byKey(const Key('budget-name'))).controller!.text,'December Plan');
    });
    test('TC-IT-BUD-151 correction after validation', () async {
      final repo=_RetryBudgetRepository();
      final c=ProviderContainer(overrides:[budgetsRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(c.dispose);
      final m=c.read(budgetMutationProvider.notifier);
      final draft=BudgetDraft(name:List.filled(101,'a').join(),limitAmount:'5000000',startDate:DateTime(2026,12,1),endDate:DateTime(2026,12,31));
      m.setDraft(draft);
      expect(await m.create(),isNull);
      expect(c.read(budgetMutationProvider).validationErrors['name'],isNotEmpty);
      m.setDraft(draft.copyWith(name:'December Plan'));
      expect(await m.create(),isNotNull);
      expect(repo.payloads.last['name'],'December Plan');
      expect(c.read(budgetMutationProvider).validationErrors,isEmpty);
      await Future<void>.delayed(Duration.zero);
    });
    test('TC-IT-BUD-140 expired period update refreshes summary', () async {
      final repo=_RetryBudgetRepository();
      final c=ProviderContainer(overrides:[budgetsRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(c.dispose);
      final sub=c.listen(budgetSummaryProvider(7),(_,__) {});
      addTearDown(sub.close);
      final original=Budget.fromJson(_budgetJson(id:7)..['start_date']='2020-01-01'..['end_date']='2020-01-31');
      expect(original.hasEnded,isTrue);
      expect((await c.read(budgetSummaryProvider(7).future)).spentAmount,'1250.00');
      final m=c.read(budgetMutationProvider.notifier);
      m.setDraft(BudgetDraft.fromBudget(original).copyWith(endDate:DateTime(2020,2,1)));
      expect(await m.update(original),isNotNull);
      expect(repo.payloads.single,{'end_date':'2020-02-01'});
      expect((await c.read(budgetSummaryProvider(7).future)).spentAmount,'1500.00');
      await Future<void>.delayed(Duration.zero);
    });
    testWidgets('TC-IT-BUD-186 planning list detail edit route', (tester) async {
      final repo=_FakeRepository(pages:{1:_page([_budget(7)],1,1)});
      final router=GoRouter(initialLocation:'/planning',routes:[
        GoRoute(path:'/planning',builder:(_,__)=>const FinancialPlanningScreen()),
        GoRoute(path:'/budgets',builder:(_,__)=>const BudgetsScreen()),
        GoRoute(path:'/budgets/:id',builder:(_,s)=>BudgetDetailScreen(budgetId:int.parse(s.pathParameters['id']!))),
        GoRoute(path:'/budgets/:id/edit',builder:(_,s)=>EditBudgetScreen(budgetId:int.parse(s.pathParameters['id']!))),
      ]);
      addTearDown(router.dispose);
      await tester.binding.setSurfaceSize(const Size(800,1800));
      addTearDown(()=>tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(ProviderScope(overrides:[budgetsRepositoryProvider.overrideWithValue(repo)],child:MaterialApp.router(theme:FinMateTheme.light(),routerConfig:router)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('budgets-entry')));
      await tester.pumpAndSettle();
      expect(find.byType(BudgetsScreen),findsOneWidget);
      await tester.tap(find.text('November Plan'));
      await tester.pumpAndSettle();
      expect(find.byType(BudgetDetailScreen),findsOneWidget);
      expect(tester.widget<BudgetDetailScreen>(find.byType(BudgetDetailScreen)).budgetId,7);
      final edit=find.text('Edit Budget').last;
      await tester.ensureVisible(edit);
      await tester.tap(edit);
      await tester.pumpAndSettle();
      expect(find.byType(EditBudgetScreen),findsOneWidget);
      expect(tester.widget<EditBudgetScreen>(find.byType(EditBudgetScreen)).budgetId,7);
      expect(find.byKey(const Key('budget-name')),findsOneWidget);
    });
  });


  group('BUD remaining local cases', () {
    test('TC-UT-BUD-027 clearing threshold characterization', () {
      final b = _budget(7);
      final payload = BudgetDraft.fromBudget(b).copyWith(alertThreshold: '').changedPayload(b);
      expect(payload.containsKey('alert_threshold'), isFalse);
      print('OBSERVED UT027: clearing threshold omits PATCH field');
    });
    test('TC-UT-BUD-033 money display characterization', () {
      expect(FinMateFormatters.money('1234.56'), '₫ 1,235');
      print('OBSERVED UT033: display rounds to whole VND');
    });
    for (final id in ['126','127','129']) {
      testWidgets('TC-IT-BUD-$id invalid dates block submit', (tester) async {
        final repo = _PendingMutationRepository();
        final c = ProviderContainer(overrides:[budgetsRepositoryProvider.overrideWithValue(repo)]);
        addTearDown(c.dispose);
        await tester.binding.setSurfaceSize(const Size(600,1200));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(UncontrolledProviderScope(container:c, child:MaterialApp(
          theme:FinMateTheme.light(),home:const BudgetFormScreen())));
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(const Key('budget-name')), 'December Plan');
        await tester.enterText(find.byKey(const Key('budget-limit')), '5000000');
        c.read(budgetMutationProvider.notifier).setDraft(BudgetDraft(
          name:'December Plan',limitAmount:'5000000',
          startDate:id=='126'?null:DateTime(2026,12,10),
          endDate:id=='127'?null:DateTime(2026,12,id=='129'?9:31)));
        await tester.pump();
        final submit = find.text('Create Budget').last;
        await tester.ensureVisible(submit);
        await tester.tap(submit);
        await tester.pump();
        expect(repo.calls,0);
        expect(find.text(id=='129'?'End date must be on or after start date.':'Select a start and end date.'),findsOneWidget);
      });
    }
    for(final id in ['155','156','159']){
      testWidgets('TC-IT-BUD-$id list recovery', (tester) async {
        final repo = _ListRecoveryRepository(id);
        await tester.binding.setSurfaceSize(const Size(600,1000));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final c = ProviderContainer(overrides:[budgetsRepositoryProvider.overrideWithValue(repo)]);
        addTearDown(c.dispose);
        await tester.pumpWidget(UncontrolledProviderScope(container:c,child:MaterialApp(
          theme:FinMateTheme.light(),home:const BudgetsScreen())));
        await tester.pumpAndSettle();
        if(id=='155'){
          expect(find.text('No Budgets Here'),findsOneWidget);
        }else if(id=='156'){
          expect(find.text('Unable to Load Budgets'),findsOneWidget);
          await tester.tap(find.text('Retry'));
          await tester.pumpAndSettle();
          expect(find.text('November Plan'),findsOneWidget);
        }else{
          await c.read(budgetsControllerProvider.notifier).loadMore();
          await tester.pumpAndSettle();
          expect(c.read(budgetsControllerProvider).items.single.id,7);
          expect(c.read(budgetsControllerProvider).isLoadingMore,isFalse);
          print('OBSERVED IT159: error panel visible: ${find.text("Unable to Load Budgets").evaluate().isNotEmpty}');
          await c.read(budgetsControllerProvider.notifier).loadMore();
          await tester.pumpAndSettle();
          expect(c.read(budgetsControllerProvider).items.map((b)=>b.id),[7,8]);
        }
      });
    }
    test('TC-IT-BUD-176 malformed money characterization',(){
      final summary = BudgetSummary.fromJson(_summary(spent:'0.001'));
      expect(summary.spentAmount,'0.001');
      expect(()=>BudgetBarSegments.fromSummary(summary),throwsFormatException);
      print('OBSERVED IT176: model accepts three decimals; allocation parser rejects');
    });
  });


  group('BUD detail integration', () {
    for (final id in ['161','163','165','166','167','169','170','171','172','173','175']) {
      testWidgets('TC-IT-BUD-$id detail response and rendering', (tester) async {
        final normal = _summary(limit: '5000000.00', spent: '2000000.00',
          allocation: '1500000.00', effectiveRemaining: '1500000.00', usage: '40.00')
          ..['remaining_amount'] = '3000000.00'
          ..['effective_budget'] = '3500000.00'
          ..['remaining_budget_days'] = 10
          ..['daily_spending_capacity'] = '150000.00'
          ..['warning_status'] = 'NORMAL';
        final data = Map<String, dynamic>.from(normal);
        if (id == '163') {
          data.addAll({'spent_amount':'4000000.00','remaining_amount':'1000000.00',
            'usage_percentage':'80.00','warning_status':'WARNING',
            'remaining_effective_budget':'-500000.00','daily_spending_capacity':'-50000.00'});
        }
        if (id == '165') {
          data.addAll({'spent_amount':'6250000.00','remaining_amount':'-1250000.00',
            'usage_percentage':'125.00','warning_status':'EXCEEDED',
            'remaining_effective_budget':'-2750000.00','daily_spending_capacity':'-275000.00'});
        }
        if (id == '166') {
          data.addAll({'spent_amount':'0.00','remaining_amount':'5000000.00',
            'usage_percentage':'0.00','total_goal_allocation':'6000000.00',
            'effective_budget':'-1000000.00','remaining_effective_budget':'-1000000.00',
            'daily_spending_capacity':'-100000.00','planning_warnings':[
              {'code':'OVER_ALLOCATED','message':'Allocation exceeds limit','suggestion':'Reduce allocation'}
            ]});
        }
        if (id == '167') data.addAll({'daily_spending_capacity':null,'remaining_budget_days':0});
        if (id == '169') data['goal_allocation_historical_snapshot'] = {'allocation':'1500000.00'};
        if (id == '175') data.addAll({'limit_amount':'9999999999999.99','spent_amount':'0.00',
          'remaining_amount':'9999999999999.99','total_goal_allocation':'0.00',
          'effective_budget':'9999999999999.99','remaining_effective_budget':'9999999999999.99',
          'usage_percentage':'0.00'});
        final repo = _DetailTestRepository(data, id);
        await tester.binding.setSurfaceSize(id == '175' ? const Size(360,800) : const Size(800,1800));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(ProviderScope(
          overrides: [budgetsRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(theme: FinMateTheme.light(), home: const BudgetDetailScreen(budgetId: 7)),
        ));
        await tester.pumpAndSettle();
        expect(repo.detailIds, [7]);
        if (id == '173') {
          expect(find.text('Budget Not Available'), findsOneWidget);
          return;
        }
        expect(repo.summaryIds, [7]);
        expect(find.text('November Plan'), findsOneWidget);
        if (id == '172') {
          expect(find.text('Summary Unavailable'), findsOneWidget);
          await tester.tap(find.text('Retry'));
          await tester.pumpAndSettle();
          expect(repo.summaryIds, [7,7]);
          return;
        }
        if (id == '161') {
          expect(find.text('ACTIVE'), findsOneWidget);
          expect(find.text('01/11/2026 – 30/11/2026'), findsOneWidget);
          expect(find.text('On track'), findsOneWidget);
          for (final label in ['Budget Limit','Actual Spending','Remaining','Usage','Goal Allocation',
            'Effective Budget','Effective Remaining','Remaining Days','Daily Spending Capacity']) {
            expect(find.text(label), findsWidgets);
          }
          expect(find.text('40.00%'), findsOneWidget);
        }
        if (id == '163') expect(find.text('Warning'), findsOneWidget);
        if (id == '165') {
          expect(find.text('Exceeded'), findsOneWidget);
          expect(find.text('125.00%'), findsOneWidget);
          expect(find.textContaining('-1,250,000'), findsWidgets);
        }
        if (id == '166') {
          expect(find.text('Allocation exceeds limit'), findsOneWidget);
          expect(find.text('Reduce allocation'), findsOneWidget);
          expect(find.textContaining('-100,000'), findsWidgets);
        }
        if (id == '167') expect(find.text('Not available'), findsOneWidget);
        if (id == '169') {
          expect(find.text('Historical Goal Allocation'), findsOneWidget);
          expect(find.textContaining('allocation: 1500000.00'), findsOneWidget);
        }
        if (id == '170' || id == '171') {
          expect(find.text('40.00%'), findsOneWidget);
          repo.failSummary = id == '171';
          data['usage_percentage'] = '50.00';
          await tester.ensureVisible(find.text('Refresh Summary'));
          await tester.tap(find.text('Refresh Summary'));
          await tester.pumpAndSettle();
          expect(repo.summaryIds, [7,7]);
          expect(find.text(id == '171' ? '40.00%' : '50.00%'), findsOneWidget);
          if (id == '171') {
            print('OBSERVED IT171: stale embedded summary; unavailable panel: ${find.text("Summary Unavailable").evaluate().isNotEmpty}');
          }
        }
        expect(tester.takeException(), isNull);
      });
    }
  });


  group('BUD CRUD and list integration', () {
    for (final id in ['137','139','142','143','145']) {
      test('TC-IT-BUD-$id mutation request and refresh', () async {
        final requests = <RequestOptions>[];
        var inactive = id == '145';
        final repo = ApiBudgetsRepository(_client((o) {
          requests.add(o);
          if (o.method == 'DELETE') {
            inactive = true;
            return {'data': {}};
          }
          if (o.method == 'PATCH' && id == '145') inactive = false;
          final b = _budgetJson(id: 7)..['status'] = inactive ? 'INACTIVE' : 'ACTIVE';
          if (id == '139' && o.method == 'PATCH') b['limit_amount'] = '6000000';
          if (o.path == '/budgets' && o.method == 'GET') {
            return {'data': {'budgets': [b], 'pagination': _pagination()}};
          }
          return {'data': {'budget': b}};
        }));
        final c = ProviderContainer(overrides: [budgetsRepositoryProvider.overrideWithValue(repo)]);
        addTearDown(c.dispose);
        final m = c.read(budgetMutationProvider.notifier);
        final original = _budget(7, inactive ? BudgetStatus.inactive : BudgetStatus.active);
        final draft = BudgetDraft.fromBudget(original);
        final signal = c.read(homeRefreshSignalProvider);
        if (id == '137') {
          m.setDraft(draft.copyWith(alertThreshold: ''));
          final result = await m.create();
          expect(result?.alertThreshold, '80.00');
          expect(requests.first.method, 'POST');
          expect(requests.first.path, '/budgets');
          expect(requests.first.data, draft.copyWith(alertThreshold: '').createPayload());
        } else if (id == '139') {
          m.setDraft(draft.copyWith(limitAmount: '6000000'));
          expect((await m.update(original))?.limitAmount, '6000000');
          expect(requests.first.method, 'PATCH');
          expect(requests.first.path, '/budgets/7');
          expect(requests.first.data, {'limit_amount': '6000000'});
        } else if (id == '142') {
          m.setDraft(draft);
          expect(await m.update(original), same(original));
          expect(requests, isEmpty);
          return;
        } else if (id == '143') {
          expect(await m.deactivate(original), isTrue);
          expect(requests.first.method, 'DELETE');
          expect(requests.first.path, '/budgets/7');
          expect((await repo.getBudget(7)).status, BudgetStatus.inactive);
        } else {
          expect((await m.reactivate(original))?.status, BudgetStatus.active);
          expect(requests.first.method, 'PATCH');
          expect(requests.first.path, '/budgets/7');
          expect(requests.first.data, {'status': 'ACTIVE'});
        }
        // Mutation starts list refresh without awaiting it. Keep the container
        // alive until that refresh settles, rather than racing Dio's interceptor.
        final deadline = DateTime.now().add(const Duration(seconds: 5));
        while (c.read(budgetsControllerProvider).status == BudgetsLoadStatus.loading &&
            DateTime.now().isBefore(deadline)) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        expect(c.read(budgetsControllerProvider).status, BudgetsLoadStatus.success);
        expect(requests.any((o) => o.method == 'GET' && o.path == '/budgets'), isTrue);
        expect(c.read(homeRefreshSignalProvider), signal + 1);
      });
    }
    for (final inactive in [false, true]) {
      test(inactive ? 'TC-IT-BUD-153 inactive filter' : 'TC-IT-BUD-152 active default', () async {
        final repo = ApiBudgetsRepository(_client((o) {
          expect(o.method, 'GET');
          expect(o.path, '/budgets');
          expect(o.queryParameters['page'], 1);
          expect(o.queryParameters['status'], inactive ? 'INACTIVE' : 'ACTIVE');
          return {'data': {'budgets': [_budgetJson(id: 7)..['status'] = inactive ? 'INACTIVE' : 'ACTIVE'], 'pagination': _pagination()}};
        }));
        final c = ProviderContainer(overrides: [budgetsRepositoryProvider.overrideWithValue(repo)]);
        addTearDown(c.dispose);
        final controller = c.read(budgetsControllerProvider.notifier);
        if (inactive) {
          await controller.changeFilter(BudgetStatus.inactive);
        } else {
          await controller.load();
        }
        expect(c.read(budgetsControllerProvider).items.single.id, 7);
        expect(c.read(budgetsControllerProvider).items.single.status, inactive ? BudgetStatus.inactive : BudgetStatus.active);
      });
    }
    test('TC-IT-BUD-157 pagination requests next page and deduplicates', () async {
      final pages = <int>[];
      final repo = ApiBudgetsRepository(_client((o) {
        final page = o.queryParameters['page'] as int;
        pages.add(page);
        return {'data': {'budgets': [_budgetJson(), if (page == 2) _budgetJson(id: 2)], 'pagination': _pagination()..['current_page'] = page..['last_page'] = 2}};
      }));
      final c = ProviderContainer(overrides: [budgetsRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(c.dispose);
      final controller = c.read(budgetsControllerProvider.notifier);
      await controller.load();
      await controller.loadMore();
      expect(pages, [1, 2]);
      expect(c.read(budgetsControllerProvider).items.map((b) => b.id), [1, 2]);
    });
  });

  group('BUD form server validation and exact payload', () {
    for (final entry in <String, List<String>>{
      '116': ['budget-name', List.filled(101, 'a').join(), 'name'],
      '123': ['budget-limit', '10000000000000', 'limit_amount'],
      '135': ['budget-threshold', '80.001', 'alert_threshold'],
      '136': ['budget-threshold', 'NaN', 'alert_threshold'],
      '119': ['budget-limit', '9999999999999.99', 'limit_amount'],
      '132': ['budget-threshold', '80.01', 'alert_threshold'],
    }.entries) {
      testWidgets('TC-IT-BUD-${entry.key} form payload and response', (tester) async {
        final valid = entry.key == '119' || entry.key == '132';
        final repo = _RecordingFormRepository(valid: valid, field: entry.value[2]);
        await tester.binding.setSurfaceSize(const Size(600, 1200));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final router = GoRouter(initialLocation: '/new', routes: [
          GoRoute(path: '/new', builder: (_, _) => const BudgetFormScreen()),
          GoRoute(path: '/budgets', builder: (_, _) => const Scaffold(body: Text('Budget list destination'))),
        ]);
        addTearDown(router.dispose);
        await tester.pumpWidget(ProviderScope(
          overrides: [budgetsRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp.router(theme: FinMateTheme.light(), routerConfig: router),
        ));
        await tester.pumpAndSettle();
        final values = {'budget-name': 'December Plan', 'budget-limit': '5000000', 'budget-threshold': '80.01', entry.value[0]: entry.value[1]};
        for (final field in values.entries) {
          final finder = find.byKey(Key(field.key));
          await tester.ensureVisible(finder);
          await tester.enterText(finder, field.value);
          await tester.pump();
        }
        await tester.ensureVisible(find.text('This Month'));
        await tester.tap(find.text('This Month'));
        await tester.pump();
        final submit = find.text('Create Budget').last;
        await tester.ensureVisible(submit);
        await tester.tap(submit);
        await tester.pumpAndSettle();
        if (valid) {
          expect(repo.payloads.single[entry.value[2]], entry.value[1]);
          expect(find.text('Budget list destination'), findsOneWidget);
        } else {
          expect(find.text('Budget list destination'), findsNothing);
          if (repo.payloads.isNotEmpty) {
            expect(repo.payloads.single[entry.value[2]], entry.value[1]);
            expect(find.text('Rejected by server'), findsOneWidget);
          } else {
            final field = tester.widget<TextFormField>(find.byKey(Key(entry.value[0])));
            expect(field.validator?.call(entry.value[1]), isNotNull);
          }
        }
      });
    }
  });

  group('BUD form validation', () {
    for (final entry in <String, List<String>>{
      '115': ['budget-name', '', 'Budget name is required.'],
      '120': ['budget-limit', '0', 'Enter a positive amount with up to 2 decimals.'],
      '121': ['budget-limit', '-1', 'Enter a positive amount with up to 2 decimals.'],
      '122': ['budget-limit', '0.001', 'Enter a positive amount with up to 2 decimals.'],
      '124': ['budget-limit', '', 'Enter a positive amount with up to 2 decimals.'],
      '134': ['budget-threshold', '100.01', 'Enter a value from 0 to 100.'],
    }.entries) {
      testWidgets('TC-IT-BUD-${entry.key} invalid form blocks create', (tester) async {
        final repo = _PendingMutationRepository();
        await tester.binding.setSurfaceSize(const Size(600, 1000));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(ProviderScope(
          overrides: [budgetsRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(theme: FinMateTheme.light(), home: const BudgetFormScreen()),
        ));
        await tester.pumpAndSettle();
        for (final field in {'budget-name': 'December Plan', 'budget-limit': '5000000', 'budget-threshold': '80.01'}.entries) {
          final finder = find.byKey(Key(field.key));
          await tester.ensureVisible(finder);
          await tester.enterText(finder, field.value);
          await tester.pump();
        }
        await tester.tap(find.text('This Month'));
        await tester.pump();
        final invalid = find.byKey(Key(entry.value[0]));
        await tester.ensureVisible(invalid);
        await tester.enterText(invalid, entry.value[1]);
        await tester.pump();
        final submit = find.text('Create Budget').last;
        await tester.ensureVisible(submit);
        await tester.tap(submit);
        await tester.pump();
        expect(find.text(entry.value[2]), findsOneWidget);
        expect(repo.calls, 0);
      });
    }
  });

  group('BUD selected unit cases', () {
    test('TC-UT-BUD-016 valid model', () {
      final b = Budget.fromJson(_budgetJson());
      expect(b.id, 1);
      expect(b.name, 'November Plan');
      expect(b.startDate, DateTime(2026, 11, 1));
      expect(b.endDate, DateTime(2026, 11, 30));
      expect(b.limitAmount, '1000.00');
    });
    test('TC-UT-BUD-017 negative summary exact values', () {
      final s = BudgetSummary.fromJson(_summary(limit: '5000000.00',
        spent: '6250000.00', allocation: '0.00', effectiveRemaining: '-1250000.00')
        ..['remaining_amount'] = '-1250000.00'
        ..['effective_budget'] = '5000000.00');
      expect(s.limitAmount, '5000000.00');
      expect(s.spentAmount, '6250000.00');
      expect(s.remainingAmount, '-1250000.00');
      expect(s.usagePercentage, '125.00');
    });
    test('TC-UT-BUD-019 missing ID', () {
      expect(() => Budget.fromJson(_budgetJson()..remove('budget_id')), throwsFormatException);
    });
    test('TC-UT-BUD-020 impossible calendar date', () {
      expect(() => Budget.fromJson(_budgetJson()..['start_date'] = '2026-02-30'), throwsFormatException);
    });
    test('TC-UT-BUD-021 unknown status', () {
      expect(() => BudgetStatus.parse('DELETED'), throwsFormatException);
    });
    test('TC-UT-BUD-024 omitted threshold and protected fields', () {
      final payload = BudgetDraft.fromBudget(_budget(1)).copyWith(alertThreshold: '').createPayload();
      for (final key in ['alert_threshold', 'status', 'spent_amount']) {
        expect(payload.containsKey(key), isFalse);
      }
    });
    test('TC-UT-BUD-025 changed limit only', () {
      final b = _budget(1);
      expect(BudgetDraft.fromBudget(b).copyWith(limitAmount: '6000000').changedPayload(b),
        {'limit_amount': '6000000'});
    });
    test('TC-UT-BUD-029 exact segment proportions', () {
      final s = BudgetBarSegments.fromSummary(BudgetSummary.fromJson(_summary(
        spent: '300.00', allocation: '200.00', effectiveRemaining: '500.00')
        ..['remaining_amount'] = '700.00'..['effective_budget'] = '800.00'
        ..['usage_percentage'] = '30.00'..['warning_status'] = 'NORMAL'));
      expect([s.spentWeight, s.goalWeight, s.remainingWeight], [3000, 2000, 5000]);
    });
    test('TC-UT-BUD-031 overallocated segments', () {
      final s = BudgetBarSegments.fromSummary(BudgetSummary.fromJson(_summary(
        spent: '800.00', allocation: '400.00', effectiveRemaining: '-200.00')
        ..['remaining_amount'] = '200.00'..['effective_budget'] = '600.00'
        ..['usage_percentage'] = '80.00'..['warning_status'] = 'WARNING'));
      expect(s.spentWeight + s.goalWeight + s.remainingWeight, 10000);
      expect(s.isOverAllocated, isTrue);
    });
    test('TC-UT-BUD-032 maximum limit with one cent spent', () {
      final s = BudgetBarSegments.fromSummary(BudgetSummary.fromJson(_summary(
        limit: '9999999999999.99', spent: '0.01', allocation: '0.00',
        effectiveRemaining: '9999999999999.98')
        ..['remaining_amount'] = '9999999999999.98'
        ..['effective_budget'] = '9999999999999.99'
        ..['usage_percentage'] = '0.00'..['warning_status'] = 'NORMAL'));
      expect(s.spentWeight + s.goalWeight + s.remainingWeight, 10000);
    });
  });
  group('BUD mutation integration', () {
    for (final editWhilePending in [false, true]) {
      test(editWhilePending ? 'TC-IT-BUD-148 edit while pending' : 'TC-IT-BUD-147 duplicate submit', () async {
        final repo = _PendingMutationRepository();
        final c = ProviderContainer(overrides: [budgetsRepositoryProvider.overrideWithValue(repo)]);
        addTearDown(c.dispose);
        final m = c.read(budgetMutationProvider.notifier);
        final draft = BudgetDraft.fromBudget(_budget(1));
        m.setDraft(draft);
        final first = m.create();
        if (editWhilePending) m.setDraft(draft.copyWith(name: 'Changed'));
        final second = m.create();
        final calls = repo.calls;
        repo.pending.complete(_budget(1));
        await Future.wait([first, second]);
        expect(calls, 1);
      });
    }
    test('TC-IT-BUD-149 create validation retains draft and field errors', () async {
      final repo = _FakeRepository(error: const ValidationApiException('Invalid', {'name': ['Too long']}));
      final c = ProviderContainer(overrides: [budgetsRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(c.dispose);
      final m = c.read(budgetMutationProvider.notifier);
      final draft = BudgetDraft.fromBudget(_budget(1)).copyWith(name: List.filled(101, 'a').join());
      m.setDraft(draft);
      expect(await m.create(), isNull);
      final state = c.read(budgetMutationProvider);
      expect(state.draft.createPayload(), draft.createPayload());
      expect(state.validationErrors, {'name': ['Too long']});
      expect(state.isSubmitting, isFalse);
    });
    test('TC-IT-BUD-150 timeout preserves draft without automatic retry', () async {
      final repo = _PendingMutationRepository();
      final c = ProviderContainer(overrides: [budgetsRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(c.dispose);
      final m = c.read(budgetMutationProvider.notifier);
      final draft = BudgetDraft.fromBudget(_budget(1));
      m.setDraft(draft);
      final result = m.create();
      repo.pending.completeError(const NetworkApiException());
      expect(await result, isNull);
      final state = c.read(budgetMutationProvider);
      expect(state.isOutcomeUnknown, isTrue);
      expect(state.draft.createPayload(), draft.createPayload());
      expect(state.isSubmitting, isFalse);
      expect(repo.calls, 1);
    });
    test('TC-IT-BUD-174 rejects summary for wrong budget ID', () async {
      final repo = ApiBudgetsRepository(_client((options) {
        expect(options.path, '/budgets/7/summary');
        return {'data': {'budget_id': 8, 'summary': _summary()}};
      }));
      await expectLater(repo.getSummary(7), throwsFormatException);
    });
  });
  group('Budget API contracts', () {
    test('strictly unwraps list, detail and summary envelopes', () async {
      final repository = ApiBudgetsRepository(
        _client((options) {
          if (options.path.endsWith('/summary')) {
            return {
              'data': {'budget_id': 1, 'summary': _summary()},
            };
          }
          if (options.path == '/budgets/1') {
            return {
              'data': {'budget': _budgetJson()},
            };
          }
          return {
            'data': {
              'budgets': [_budgetJson()],
              'pagination': _pagination(),
            },
          };
        }),
      );
      expect((await repository.getBudgets()).items.single.id, 1);
      expect((await repository.getBudget(1)).name, 'November Plan');
      expect((await repository.getSummary(1)).remainingAmount, '-250.00');
    });

    test('rejects malformed successful envelopes', () async {
      final repository = ApiBudgetsRepository(
        _client((_) => {'data': <String, dynamic>{}}),
      );
      await expectLater(repository.getBudget(1), throwsFormatException);
      await expectLater(repository.getBudgets(), throwsFormatException);
      await expectLater(repository.getSummary(1), throwsFormatException);
    });

    test('parses nullable capacity, negative money and over 100 percent', () {
      final summary = BudgetSummary.fromJson(_summary());
      expect(summary.dailySpendingCapacity, isNull);
      expect(summary.remainingAmount, '-250.00');
      expect(summary.usagePercentage, '125.00');
      expect(summary.warningStatus, BudgetWarningStatus.exceeded);
    });

    test('DATE serialization and changed payload are exact', () {
      final original = Budget.fromJson(_budgetJson());
      final draft = BudgetDraft.fromBudget(original).copyWith(name: 'Updated');
      expect(serializeBudgetDate(DateTime(2027, 1, 2)), '2027-01-02');
      expect(draft.changedPayload(original), {'name': 'Updated'});
      expect(draft.createPayload(), isNot(contains('status')));
    });
  });

  group('Budget controller safety', () {
    test('paginates with deduplication', () async {
      final repo = _FakeRepository(
        pages: {
          1: _page([_budget(1)], 1, 2),
          2: _page([_budget(1), _budget(2)], 2, 2),
        },
      );
      final container = ProviderContainer(
        overrides: [budgetsRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      await container.read(budgetsControllerProvider.notifier).load();
      await container.read(budgetsControllerProvider.notifier).loadMore();
      expect(container.read(budgetsControllerProvider).items.map((e) => e.id), [
        1,
        2,
      ]);
    });

    test('filter change rejects stale response', () async {
      final first = Completer<BudgetPage>();
      final second = Completer<BudgetPage>();
      final repo = _DeferredRepository(first, second);
      final container = ProviderContainer(
        overrides: [budgetsRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      final controller = container.read(budgetsControllerProvider.notifier);
      final old = controller.load();
      final changed = controller.changeFilter(BudgetStatus.inactive);
      second.complete(_page([_budget(2, BudgetStatus.inactive)], 1, 1));
      await changed;
      first.complete(_page([_budget(1)], 1, 1));
      await old;
      expect(container.read(budgetsControllerProvider).items.single.id, 2);
    });

    test('409, 422 and timeout preserve mutation draft', () async {
      for (final error in <Object>[
        const ConflictApiException('Conflict'),
        const ValidationApiException('Invalid', {
          'name': ['Required'],
        }),
        const NetworkApiException(),
      ]) {
        final repo = _FakeRepository(error: error);
        final container = ProviderContainer(
          overrides: [budgetsRepositoryProvider.overrideWithValue(repo)],
        );
        addTearDown(container.dispose);
        const draft = BudgetDraft(
          name: 'Keep me',
          limitAmount: '100.00',
          startDate: null,
          endDate: null,
        );
        container.read(budgetMutationProvider.notifier).setDraft(draft);
        await container
            .read(budgetMutationProvider.notifier)
            .reactivate(_budget(1, BudgetStatus.inactive));
        expect(container.read(budgetMutationProvider).draft.name, 'Keep me');
      }
    });
  });

  group('Budget allocation visualization', () {
    test('normal allocation uses exact scaled integer proportions', () {
      final summary = BudgetSummary.fromJson(
        _summary(
          limit: '3000000.00',
          spent: '65000.00',
          allocation: '1640288.00',
          effectiveRemaining: '1294712.00',
          usage: '2.17',
        ),
      );
      final segments = BudgetBarSegments.fromSummary(summary);
      expect(segments.spentWeight, 216);
      expect(segments.goalWeight, 5467);
      expect(segments.remainingWeight, 4317);
      expect(segments.isOverAllocated, isFalse);
      expect(summary.spentAmount, '65000.00');
      expect(summary.totalGoalAllocation, '1640288.00');
      expect(summary.remainingEffectiveBudget, '1294712.00');
    });

    test('zero allocation and zero spending remain valid segments', () {
      final noAllocation = BudgetBarSegments.fromSummary(
        BudgetSummary.fromJson(
          _summary(
            spent: '100.00',
            allocation: '0.00',
            effectiveRemaining: '900.00',
          ),
        ),
      );
      expect(noAllocation.goalWeight, 0);
      expect(noAllocation.remainingWeight, 9000);

      final noSpending = BudgetBarSegments.fromSummary(
        BudgetSummary.fromJson(
          _summary(
            spent: '0.00',
            allocation: '400.00',
            effectiveRemaining: '600.00',
          ),
        ),
      );
      expect(noSpending.spentWeight, 0);
      expect(noSpending.goalWeight, 4000);
      expect(noSpending.remainingWeight, 6000);
    });

    test('negative remaining and over-allocation never overflow weights', () {
      for (final summary in [
        _summary(
          spent: '700.00',
          allocation: '500.00',
          effectiveRemaining: '-200.00',
        ),
        _summary(
          spent: '0.00',
          allocation: '1500.00',
          effectiveRemaining: '-500.00',
        ),
      ]) {
        final segments = BudgetBarSegments.fromSummary(
          BudgetSummary.fromJson(summary),
        );
        expect(segments.remainingWeight, 0);
        expect(segments.spentWeight + segments.goalWeight, 10000);
        expect(segments.isOverAllocated, isTrue);
      }
    });

    test('large decimal values are parsed without floating point loss', () {
      expect(
        parseBudgetMoney('9999999999999.99'),
        BigInt.parse('999999999999999'),
      );
      final segments = BudgetBarSegments.fromSummary(
        BudgetSummary.fromJson(
          _summary(
            limit: '9999999999999.99',
            spent: '1.00',
            allocation: '9999999999998.99',
            effectiveRemaining: '0.00',
          ),
        ),
      );
      expect(segments.spentWeight + segments.goalWeight, 10000);
    });

    testWidgets('list and detail bar share colors, labels and never overflow', (
      tester,
    ) async {
      final summary = BudgetSummary.fromJson(
        _summary(
          spent: '700.00',
          allocation: '500.00',
          effectiveRemaining: '-200.00',
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: FinMateTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  BudgetCard(
                    budget: Budget.fromJson(
                      _budgetJson()
                        ..['summary'] = _summary(
                          spent: '700.00',
                          allocation: '500.00',
                          effectiveRemaining: '-200.00',
                        ),
                    ),
                    onTap: () {},
                  ),
                  BudgetAllocationBar(summary: summary),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('budget-allocation-bar')), findsNWidgets(2));
      expect(find.text('Actual Spending'), findsNWidgets(2));
      expect(find.text('Goal Allocation'), findsAtLeastNWidgets(2));
      expect(find.text('Effective Remaining'), findsNWidgets(2));
      expect(find.textContaining('₫ -200'), findsNWidgets(2));
      final spentHeight = tester
          .getSize(find.byKey(const Key('budget-spent-segment')).first)
          .height;
      final goalHeight = tester
          .getSize(find.byKey(const Key('budget-goal-segment')).first)
          .height;
      expect(spentHeight, greaterThan(0));
      expect(goalHeight, spentHeight);
      expect(tester.takeException(), isNull);
    });
  });

  for (final size in const [Size(360, 800), Size(393, 852), Size(412, 917)]) {
    testWidgets(
      'planning entry and budget card fit ${size.width}x${size.height}',
      (tester) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          MaterialApp(
            theme: FinMateTheme.light(),
            home: const FinancialPlanningScreen(),
          ),
        );
        expect(find.byKey(const Key('budgets-entry')), findsOneWidget);
        expect(find.text('Saving Goals'), findsOneWidget);
        await tester.pumpWidget(
          MaterialApp(
            theme: FinMateTheme.light(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: BudgetCard(budget: _budget(1), onTap: () {}),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.text('125.00% spent'), findsOneWidget);
        expect(find.text('Actual Spending'), findsOneWidget);
        expect(find.text('Goal Allocation'), findsAtLeastNWidgets(2));
        expect(tester.takeException(), isNull);
      },
    );
  }
}

ApiClient _client(Map<String, dynamic> Function(RequestOptions) response) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) => handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: response(options),
        ),
      ),
    ),
  );
  return ApiClient(dio);
}

Map<String, dynamic> _budgetJson({int id = 1}) => {
  'budget_id': id,
  'name': 'November Plan',
  'limit_amount': '1000.00',
  'start_date': '2026-11-01',
  'end_date': '2026-11-30',
  'alert_threshold': '80.00',
  'status': 'ACTIVE',
  'summary': _summary(),
};
Map<String, dynamic> _summary({
  String limit = '1000.00',
  String spent = '1250.00',
  String allocation = '100.00',
  String effectiveRemaining = '-350.00',
  String usage = '125.00',
}) => {
  'limit_amount': limit,
  'spent_amount': spent,
  'remaining_amount': '-250.00',
  'usage_percentage': usage,
  'warning_status': 'EXCEEDED',
  'total_goal_allocation': allocation,
  'effective_budget': '900.00',
  'remaining_effective_budget': effectiveRemaining,
  'remaining_budget_days': 0,
  'daily_spending_capacity': null,
  'goal_allocations': <Object>[],
  'goal_allocation_historical_snapshot': null,
  'planning_warnings': <Object>[],
};
Map<String, dynamic> _pagination() => {
  'current_page': 1,
  'per_page': 15,
  'total': 1,
  'last_page': 1,
};
Budget _budget(int id, [BudgetStatus status = BudgetStatus.active]) =>
    Budget.fromJson(_budgetJson(id: id)..['status'] = status.wireValue);
BudgetPage _page(List<Budget> items, int page, int last) => BudgetPage(
  items: items,
  pagination: BudgetPagination(
    currentPage: page,
    perPage: 15,
    total: items.length,
    lastPage: last,
  ),
);

class _FakeRepository implements BudgetsRepository {
  _FakeRepository({this.pages = const {}, this.error});
  final Map<int, BudgetPage> pages;
  final Object? error;
  Never _throw() => throw error!;
  @override
  Future<Budget> createBudget(Map<String, dynamic> payload) async =>
      error == null ? _budget(1) : _throw();
  @override
  Future<void> deactivateBudget(int id) async {
    if (error != null) _throw();
  }

  @override
  Future<Budget> getBudget(int id) async => _budget(id);
  @override
  Future<BudgetPage> getBudgets({
    BudgetStatus? status,
    int page = 1,
    int perPage = 15,
  }) async => pages[page] ?? _page([], 1, 1);
  @override
  Future<BudgetSummary> getSummary(int id) async => _budget(id).summary!;
  @override
  Future<Budget> updateBudget(int id, Map<String, dynamic> payload) async =>
      error == null ? _budget(id) : _throw();
}

class _DeferredRepository extends _FakeRepository {
  _DeferredRepository(this.first, this.second);
  final Completer<BudgetPage> first;
  final Completer<BudgetPage> second;
  int calls = 0;
  @override
  Future<BudgetPage> getBudgets({
    BudgetStatus? status,
    int page = 1,
    int perPage = 15,
  }) => calls++ == 0 ? first.future : second.future;
}

class _PendingMutationRepository extends _FakeRepository {
  final pending = Completer<Budget>();
  int calls = 0;
  @override
  Future<Budget> createBudget(Map<String, dynamic> payload) {
    calls++;
    return pending.future;
  }
}

class _RecordingFormRepository extends _FakeRepository {
  _RecordingFormRepository({required this.valid, required this.field});
  final bool valid;
  final String field;
  final payloads = <Map<String, dynamic>>[];
  @override
  Future<Budget> createBudget(Map<String, dynamic> payload) async {
    payloads.add(Map<String, dynamic>.from(payload));
    if (!valid) throw ValidationApiException('Invalid', {field: ['Rejected by server']});
    return _budget(7);
  }
}

class _DetailTestRepository extends _FakeRepository {
  _DetailTestRepository(this.data, this.caseId);
  final Map<String,dynamic> data;
  final String caseId;
  final detailIds = <int>[];
  final summaryIds = <int>[];
  bool failSummary = false;
  @override
  Future<Budget> getBudget(int id) async {
    detailIds.add(id);
    if (caseId == '173') throw StateError('detail unavailable');
    return Budget.fromJson(_budgetJson(id:id)..['summary'] =
      caseId == '172' ? null : Map<String,dynamic>.from(data));
  }
  @override
  Future<BudgetSummary> getSummary(int id) async {
    summaryIds.add(id);
    if (failSummary || caseId == '172') throw StateError('summary unavailable');
    return BudgetSummary.fromJson(data);
  }
}

class _ListRecoveryRepository extends _FakeRepository {
  _ListRecoveryRepository(this.caseId);
  final String caseId;
  int calls=0;
  int nextCalls=0;
  @override
  Future<BudgetPage> getBudgets({BudgetStatus? status,int page=1,int perPage=15}) async {
    calls++;
    if(caseId=='155') return _page([],1,1);
    if(caseId=='156' && calls==1) throw StateError('offline');
    if(page==2 && nextCalls++==0) throw StateError('page unavailable');
    return _page([_budget(page==1?7:8)],page,caseId=='159'?2:1);
  }
}

class _RetryBudgetRepository extends _FakeRepository {
  _RetryBudgetRepository({this.conflict=false});
  final bool conflict;
  final payloads=<Map<String,dynamic>>[];
  bool updated=false;
  @override
  Future<Budget> createBudget(Map<String,dynamic> payload) async {
    payloads.add(Map.of(payload));
    if(conflict) throw const ConflictApiException('Conflict');
    if(payloads.length==1) throw const ValidationApiException('Invalid',{'name':['Too long']});
    return _budget(7);
  }
  @override
  Future<Budget> updateBudget(int id,Map<String,dynamic> payload) async {
    payloads.add(Map.of(payload));
    updated=true;
    return Budget.fromJson(_budgetJson(id:id)..['start_date']='2020-01-01'..['end_date']=payload['end_date']);
  }
  @override
  Future<BudgetSummary> getSummary(int id) async => BudgetSummary.fromJson(_summary(spent:updated?'1500.00':'1250.00'));
}

class _ExpenseBudgetRepository extends _FakeRepository {
  _ExpenseBudgetRepository(this.known);
  final bool known;
  String spent='1250.00';
  int listCalls=0;
  @override
  Future<BudgetPage> getBudgets({BudgetStatus? status,int page=1,int perPage=15}) async {
    listCalls++;
    return _page(known?[await getBudget(7)]:[],1,1);
  }
  @override
  Future<Budget> getBudget(int id) async => Budget.fromJson(_budgetJson(id:id)..['summary']=_summary(spent:spent));
  @override
  Future<BudgetSummary> getSummary(int id) async => BudgetSummary.fromJson(_summary(spent:spent));
}

class _GoalBudgetRepository extends _FakeRepository {
  String allocation='100.00';
  int listCalls=0;
  @override
  Future<BudgetPage> getBudgets({BudgetStatus? status,int page=1,int perPage=15}) async {
    listCalls++;
    return _page([await getBudget(7)],1,1);
  }
  @override
  Future<Budget> getBudget(int id) async => Budget.fromJson(_budgetJson(id:id)..['summary']=_summary(allocation:allocation));
  @override
  Future<BudgetSummary> getSummary(int id) async => BudgetSummary.fromJson(_summary(allocation:allocation));
}

class _HomeBudgetRepository extends _FakeRepository {
  final requestedPages=<int>[];
  @override
  Future<BudgetPage> getBudgets({BudgetStatus? status,int page=1,int perPage=15}) async {
    requestedPages.add(page);
    final now=DateTime.now();
    final items=page==1?List.generate(100,(i)=>Budget.fromJson(_budgetJson(id:i+1)
      ..['start_date']=serializeBudgetDate(DateTime(now.year,now.month,now.day-101+i))
      ..['end_date']=serializeBudgetDate(DateTime(now.year,now.month,now.day-101+i)))):
      [Budget.fromJson(_budgetJson(id:101)..['start_date']=serializeBudgetDate(now)..['end_date']=serializeBudgetDate(now))];
    return BudgetPage(items:items,pagination:BudgetPagination(currentPage:page,perPage:100,total:101,lastPage:2));
  }
}
