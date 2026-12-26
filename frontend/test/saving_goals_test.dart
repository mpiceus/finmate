import 'package:finmate_app/features/reports/data/models/report_models.dart';
import 'package:finmate_app/features/reports/data/reports_repository.dart';
import 'package:finmate_app/features/reports/presentation/screens/analytics_screen.dart';
import 'dart:async';
import 'package:finmate_app/features/budgets/presentation/providers/budgets_controller.dart';
import 'package:finmate_app/features/home/presentation/providers/home_controller.dart';
import 'package:finmate_app/features/reports/presentation/providers/analytics_controller.dart';
import 'package:finmate_app/features/saving_goals/presentation/screens/saving_goal_detail_screen.dart';

import 'package:dio/dio.dart';
import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/core/network/api_exception.dart';
import 'package:finmate_app/core/theme/finmate_theme.dart';
import 'package:finmate_app/features/accounts/data/models/account.dart';
import 'package:finmate_app/features/accounts/presentation/providers/accounts_controller.dart';
import 'package:finmate_app/features/budgets/presentation/screens/financial_planning_screen.dart';
import 'package:finmate_app/features/saving_goals/data/models/saving_goal.dart';
import 'package:finmate_app/features/saving_goals/data/models/saving_goal_page.dart';
import 'package:finmate_app/features/saving_goals/data/saving_goals_repository.dart';
import 'package:finmate_app/features/saving_goals/presentation/providers/saving_goals_controller.dart';
import 'package:finmate_app/features/saving_goals/presentation/screens/goal_contribution_screen.dart';
import 'package:finmate_app/features/saving_goals/presentation/widgets/saving_goal_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('TC-IT-SAV-144 report UI after cancel and reload', (tester) async {
    await tester.binding.setSurfaceSize(const Size(412,917));
    addTearDown(()=>tester.binding.setSurfaceSize(null));
    final repo=_RefreshProbe();
    var reportCalls=0;
    final reports=ApiReportsRepository(_client((options) {
      if(options.path=='/reports/saving-goals') {
        reportCalls++;
        final cancelled=repo.cancelledId!=null;
        return {'success':true,'data':{'goals':[{
          ..._savReportGoal(),
          if(cancelled) ...{'status':'CANCELLED','planning_status':'CANCELLED','saved_amount':'0.00','progress_percentage':'0.00'},
        }]},'message':'ok'};
      }
      return _savReportResponse(options);
    }));
    final c=ProviderContainer(overrides:[
      savingGoalsRepositoryProvider.overrideWithValue(repo),
      reportsRepositoryProvider.overrideWithValue(reports),
      budgetsControllerProvider.overrideWith(()=>_BudgetRefreshProbe()),
      accountsControllerProvider.overrideWith(()=>_AccountRefreshProbe()),
    ]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container:c,child:MaterialApp(theme:FinMateTheme.light(),home:const AnalyticsScreen())));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Travel'),300,scrollable:find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(find.text('ON TRACK'),findsOneWidget);
    expect(find.text('25.00%'),findsOneWidget);
    expect(await c.read(goalMutationProvider.notifier).cancel(1),isTrue);
    await tester.pumpAndSettle();
    final stale=find.text('ON TRACK').evaluate().isNotEmpty;
    final oldProgress=find.text('25.00%').evaluate().isNotEmpty;
    print('Q-SAV-FE-02 UI after cancel stale=$stale oldProgress=$oldProgress reportCalls=$reportCalls');
    final reload=c.read(analyticsControllerProvider.notifier).load(refresh:true);
    await tester.pumpAndSettle();
    await reload;
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Travel'),300,scrollable:find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(find.text('CANCELLED'),findsOneWidget);
    expect(find.text('0.00%'),findsOneWidget);
    print('Q-SAV-FE-02 UI after reload CANCELLED 0.00% reportCalls=$reportCalls');
    expect(tester.takeException(),isNull);
  });

  testWidgets('TC-IT-SAV-147 UI pending edit reproduction', (tester) async {
    await tester.binding.setSurfaceSize(const Size(412,1000));
    addTearDown(()=>tester.binding.setSurfaceSize(null));
    final repo=_ContributionProbe();
    await tester.pumpWidget(ProviderScope(overrides:[
      savingGoalsRepositoryProvider.overrideWithValue(repo),
      goalReservationsProvider.overrideWith((_) async=>[ReservationAccount.fromJson(_reservation())]),
      accountLookupProvider.overrideWith((_) async=><int,Account>{}),
    ],child:MaterialApp(theme:FinMateTheme.light(),home:const GoalContributionScreen(goalId:1))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('goal-contribution-account-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cash').last);
    await tester.pumpAndSettle();
    final amount=find.byType(TextFormField).first;
    await tester.enterText(amount,'100.00');
    await tester.ensureVisible(find.text('Reserve for Goal'));
    await tester.tap(find.text('Reserve for Goal'));
    await tester.pumpAndSettle();
    expect(repo.payloads,hasLength(1));
    expect(find.text('Reserving…'),findsOneWidget);
    await tester.ensureVisible(amount);
    await tester.enterText(amount,'200.00');
    await tester.pumpAndSettle();
    final unlocked=find.text('Reserve for Goal').evaluate().isNotEmpty;
    if(unlocked){
      await tester.ensureVisible(find.text('Reserve for Goal'));
      await tester.tap(find.text('Reserve for Goal'));
      await tester.pumpAndSettle();
    }
    print('Q-SAV-FE-04 UI unlocked=$unlocked requests=${repo.payloads.length}');
    repo.pending.completeError(const NetworkApiException());
    await tester.pumpAndSettle();
    expect(tester.takeException(),isNull);
  });
  group('SAV V1 cross-feature refresh', () {
    for (final cancel in [true,false]) {
      test(cancel ? 'TC-IT-SAV-144 PARTIAL OBSERVED cancel refresh' : 'TC-IT-SAV-145 PARTIAL OBSERVED contribution refresh', () async {
        final repo = _RefreshProbe();
        final budgets = _BudgetRefreshProbe();
        final accounts = _AccountRefreshProbe();
        final c = ProviderContainer(overrides:[
          savingGoalsRepositoryProvider.overrideWithValue(repo),
          budgetsControllerProvider.overrideWith(()=>budgets),
          accountsControllerProvider.overrideWith(()=>accounts),
        ]);
        addTearDown(c.dispose);
        final sub = c.listen(savingGoalDetailProvider(1),(_,__) {});
        addTearDown(sub.close);
        final before = await c.read(savingGoalDetailProvider(1).future);
        final reservedBefore = (await c.read(goalReservationsProvider.future)).single;
        final homeBefore = c.read(homeRefreshSignalProvider);
        final reportBefore = c.read(reportRefreshSignalProvider).goals;
        c.read(accountsControllerProvider);
        c.read(budgetsControllerProvider);
        final m = c.read(goalMutationProvider.notifier);
        if (cancel) {
          expect(await m.cancel(1),isTrue);
          expect(repo.cancelledId,1);
        } else {
          m.setContributionDraft(const ContributionDraft(accountId:4,amount:'100.00'));
          expect(await m.contribute(1),isNotNull);
          expect(repo.contributedId,1);
        }
        final after = await c.read(savingGoalDetailProvider(1).future);
        final reservedAfter = (await c.read(goalReservationsProvider.future)).single;
        expect(before.status,SavingGoalStatus.inProgress);
        expect(after.status,cancel?SavingGoalStatus.cancelled:SavingGoalStatus.inProgress);
        expect(reservedBefore.currentBalance,reservedAfter.currentBalance);
        expect(reservedAfter.availableBalance,cancel?'1000.00':'700.00');
        expect(c.read(homeRefreshSignalProvider),homeBefore+1);
        expect(budgets.loads,1);
        print('Q-SAV-FE-02 cancel=$cancel reportGoalsDelta=${c.read(reportRefreshSignalProvider).goals-reportBefore} accountLoads=${accounts.loads} budgetLoads=${budgets.loads}');
      });
    }
  });
  group('SAV V1 rejection and detail', () {
    test('TC-IT-SAV-134 PARTIAL name length rejection retains draft', () async {
      final name = List.filled(101, 'a').join();
      final repo = _FakeRepo(error: const ValidationApiException('Invalid name', {'name':['Maximum 100 characters']}));
      final c = ProviderContainer(overrides:[savingGoalsRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(c.dispose);
      final m = c.read(goalMutationProvider.notifier);
      m.setGoalDraft(SavingGoalDraft(name:name,targetAmount:'20000000.00',startDate:DateTime(2026,12,1)));
      expect(await m.create(),isNull);
      expect(repo.createCalls,1);
      expect(c.read(goalMutationProvider).goalDraft.name,name);
      expect(c.read(goalMutationProvider).validationErrors['name'],isNotEmpty);
    });
    test('TC-IT-SAV-139 PARTIAL excessive release rejection', () async {
      final repo = _RejectionProbe();
      final c = ProviderContainer(overrides:[savingGoalsRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(c.dispose);
      final m = c.read(goalMutationProvider.notifier);
      expect(await m.release(1,2,const ReleaseDraft(amount:'5000000.01')),isNull);
      expect(repo.releaseRequest,[1,2,{'amount':'5000000.01'}]);
      expect(c.read(goalMutationProvider).validationErrors['amount'],isNotEmpty);
    });
    test('TC-IT-SAV-143 PARTIAL aggregate completion rejection', () async {
      final repo = _RejectionProbe();
      final c = ProviderContainer(overrides:[savingGoalsRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(c.dispose);
      final m = c.read(goalMutationProvider.notifier);
      final allocations = [
        const CompletionAllocation(accountId:4,categoryId:3,amount:'12000000.00'),
        const CompletionAllocation(accountId:4,categoryId:3,amount:'9000000.00'),
      ];
      expect(await m.complete(1,allocations),isNull);
      expect(repo.completionRequest,[1,{'expenses':[
        {'account_id':4,'category_id':3,'amount':'12000000.00'},
        {'account_id':4,'category_id':3,'amount':'9000000.00'},
      ]}]);
      expect(c.read(goalMutationProvider).validationErrors['expenses'],isNotEmpty);
    });
    for (final completed in [false,true]) {
      testWidgets(completed ? 'TC-IT-SAV-141 completed detail read only' : 'TC-IT-SAV-140 target reached still active', (tester) async {
        await tester.binding.setSurfaceSize(const Size(412,917));
        addTearDown(()=>tester.binding.setSurfaceSize(null));
        final goal = SavingGoal.fromJson({
          ..._goalJson(status:completed?'COMPLETED':'IN_PROGRESS'),
          'target_amount':'20000000.00',
          'summary':{..._projection(),'saved_amount':completed?'0.00':'20000000.00',
            'remaining_amount':'0.00','progress_percentage':'100.00','target_reached':true,
            'planning_status':completed?'COMPLETED':'TARGET_REACHED'},
        });
        await tester.pumpWidget(ProviderScope(overrides:[
          savingGoalDetailProvider(1).overrideWith((_) async=>goal),
          goalContributionsProvider(1).overrideWith((_) async=>[]),
        ],child:MaterialApp(theme:FinMateTheme.light(),home:const SavingGoalDetailScreen(goalId:1))));
        await tester.pumpAndSettle();
        expect(find.textContaining('100.00%'),findsOneWidget);
        expect(find.text('Edit'),completed?findsNothing:findsOneWidget);
        expect(find.text('Add Savings'),completed?findsNothing:findsOneWidget);
        expect(find.text('Complete'),completed?findsNothing:findsOneWidget);
        expect(tester.takeException(),isNull);
      });
    }
  });
  group('SAV V1 request and response integration', () {
    test('TC-IT-SAV-133 PARTIAL create request and zero saved response', () async {
      final draft = SavingGoalDraft(name: 'Mua laptop', targetAmount: '20000000.00',
        startDate: DateTime(2026,12,1), deadline: DateTime(2027,12,31));
      final repo = ApiSavingGoalsRepository(_client((o) {
        expect(o.method, 'POST');
        expect(o.path, '/saving-goals');
        expect(o.data, {'name':'Mua laptop','target_amount':'20000000.00',
          'start_date':'2026-12-01','deadline':'2027-12-31'});
        return {'data': {'goal': {..._goalJson(), 'name':'Mua laptop',
          'target_amount':'20000000.00', 'summary': {..._projection(),
            'saved_amount':'0.00','remaining_amount':'20000000.00','progress_percentage':'0.00'}}}};
      }));
      final goal = await repo.createGoal(draft.createPayload());
      expect(goal.name, 'Mua laptop');
      expect(goal.summary.savedAmount, '0.00');
    });
    test('TC-IT-SAV-135 PARTIAL patch only changed target', () async {
      final original = SavingGoal.fromJson({..._goalJson(), 'target_amount':'20000000.00'});
      final draft = SavingGoalDraft.fromGoal(original).copyWith(targetAmount:'21000000.00');
      final repo = ApiSavingGoalsRepository(_client((o) {
        expect(o.method, 'PATCH');
        expect(o.path, '/saving-goals/1');
        expect(o.data, {'target_amount':'21000000.00'});
        return {'data': {'goal': {..._goalJson(), 'target_amount':'21000000.00'}}};
      }));
      expect((await repo.updateGoal(original.id,draft.changedPayload(original))).targetAmount,'21000000.00');
    });
    test('TC-IT-SAV-136 PARTIAL contribution at available balance', () async {
      final repo = ApiSavingGoalsRepository(_client((o) {
        if (o.path.endsWith('/reservations')) {
          return {'data': {'accounts': [{..._reservation(), 'current_balance':'12000000.00',
            'reserved_balance':'12000000.00','available_balance':'0.00'}]}};
        }
        expect(o.method,'POST');
        expect(o.path,'/saving-goals/1/contributions');
        expect(o.data,{'account_id':4,'amount':'7000000.00'});
        return {'data': {'contribution': {..._contribution(),'amount':'7000000.00'},
          'goal_summary': {..._projection(),'saved_amount':'12000000.00',
            'remaining_amount':'8000000.00','progress_percentage':'60.00'}}};
      }));
      final result = await repo.contribute(1,const ContributionDraft(accountId:4,amount:'7000000.00').payload());
      expect(result.summary.savedAmount,'12000000.00');
      expect(result.contribution?.accountId,4);
      final account = (await repo.getReservations()).single;
      expect(account.currentBalance,'12000000.00');
      expect(account.availableBalance,'0.00');
    });
    test('TC-IT-SAV-138 PARTIAL release linked to original contribution', () async {
      final repo = ApiSavingGoalsRepository(_client((o) {
        final release = {..._contribution(type:'RELEASE',source:2),'contribution_id':3,'amount':'1000000.00'};
        if (o.method == 'GET') {
          expect(o.path,'/saving-goals/1/contributions');
          return {'data':{'contributions':[{..._contribution(),'amount':'5000000.00'},release]}};
        }
        expect(o.method,'POST');
        expect(o.path,'/saving-goals/1/contributions/2/releases');
        expect(o.data,{'amount':'1000000.00'});
        return {'data':{'release':release,'goal_summary':{..._projection(),'saved_amount':'4000000.00'}}};
      }));
      final result = await repo.release(1,2,const ReleaseDraft(amount:'1000000.00').payload());
      expect(result.summary.savedAmount,'4000000.00');
      expect(result.release?.sourceContributionId,2);
      final history = await repo.getContributions(1);
      expect(history.map((e)=>e.entryType),['CONTRIBUTION','RELEASE']);
      expect(history.last.sourceContributionId,history.first.id);
    });
    test('TC-IT-SAV-142 PARTIAL completion sends two expenses', () async {
      final expenses = [
        const CompletionAllocation(accountId:4,categoryId:3,amount:'12000000.00'),
        const CompletionAllocation(accountId:4,categoryId:3,amount:'7000000.00'),
      ];
      final repo = ApiSavingGoalsRepository(_client((o) {
        expect(o.method,'POST');
        expect(o.path,'/saving-goals/1/completion');
        expect(o.data,{'expenses':[
          {'account_id':4,'category_id':3,'amount':'12000000.00'},
          {'account_id':4,'category_id':3,'amount':'7000000.00'},
        ]});
        return {'data':{'goal':{..._goalJson(status:'COMPLETED'),'target_amount':'20000000.00',
          'summary':{..._projection(),'saved_amount':'0.00','remaining_amount':'0.00',
            'progress_percentage':'100.00','target_reached':true,'planning_status':'COMPLETED'}},
          'transactions':[{'transaction_id':9},{'transaction_id':10}]}};
      }));
      final result = await repo.complete(1,{'expenses':expenses.map((e)=>e.payload()).toList()});
      expect(result.goal.status,SavingGoalStatus.completed);
      expect(result.transactions.map((e)=>e['transaction_id']),[9,10]);
    });
  });
  group('SAV V1 selected UT', () {
    test('TC-UT-SAV-001 maximum decimal', () {
      final goal = SavingGoal.fromJson({..._goalJson(), 'target_amount': '9999999999999.99'});
      expect(goal.targetAmount, '9999999999999.99');
      expect(SavingGoalDraft.fromGoal(goal).createPayload()['target_amount'], '9999999999999.99');
    });
    test('TC-UT-SAV-002 OBSERVED invalid date', () {
      try {
        final goal = SavingGoal.fromJson({..._goalJson(), 'deadline': '2026-02-30'});
        print('Q-SAV-FE-01 parsed deadline: ${goal.deadline}');
      } on FormatException {
        print('Q-SAV-FE-01 rejected invalid date');
      }
    });
    test('TC-UT-SAV-003 clear optional fields', () {
      final goal = SavingGoal.fromJson({..._goalJson(), 'description': 'Laptop'});
      final draft = SavingGoalDraft.fromGoal(goal).copyWith(clearDeadline: true, description: '');
      expect(draft.changedPayload(goal), {'deadline': null, 'description': null});
    });
    test('TC-UT-SAV-004 completed goal cannot mutate', () {
      expect(_goal(1, status: 'COMPLETED').canMutate, isFalse);
    });
  });
  group('SAV V1 selected controller safety', () {
    test('TC-IT-SAV-137 contribution rejection', () async {
      final repo = _ContributionProbe(error: const ValidationApiException('Insufficient available balance', {'amount': ['Insufficient available balance']}));
      final c = ProviderContainer(overrides: [savingGoalsRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(c.dispose);
      final m = c.read(goalMutationProvider.notifier);
      m.setContributionDraft(const ContributionDraft(accountId: 4, amount: '7000000.01'));
      expect(await m.contribute(1), isNull);
      expect(repo.payloads.single, {'account_id': 4, 'amount': '7000000.01'});
      expect(c.read(goalMutationProvider).validationErrors['amount'], isNotEmpty);
      expect(c.read(goalMutationProvider).contributionDraft.amount, '7000000.01');
    });
    test('TC-IT-SAV-146 repeated submit', () async {
      final repo = _ContributionProbe();
      final c = ProviderContainer(overrides: [savingGoalsRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(c.dispose);
      final m = c.read(goalMutationProvider.notifier);
      m.setContributionDraft(const ContributionDraft(accountId: 4, amount: '1000000.00'));
      final first = m.contribute(1);
      expect(c.read(goalMutationProvider).isSubmitting, isTrue);
      expect(await m.contribute(1), isNull);
      expect(repo.payloads, hasLength(1));
      repo.pending.completeError(const NetworkApiException());
      await first;
    });
    test('TC-IT-SAV-147 OBSERVED editing while pending', () async {
      final repo = _ContributionProbe();
      final c = ProviderContainer(overrides: [savingGoalsRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(c.dispose);
      final m = c.read(goalMutationProvider.notifier);
      m.setContributionDraft(const ContributionDraft(accountId: 4, amount: '1000000.00'));
      final first = m.contribute(1);
      m.setContributionDraft(const ContributionDraft(accountId: 4, amount: '2000000.00'));
      final locked = c.read(goalMutationProvider).isSubmitting;
      final second = m.contribute(1);
      print('Q-SAV-FE-04 locked=$locked requests=${repo.payloads.length}');
      repo.pending.completeError(const NetworkApiException());
      await Future.wait([first, second]);
    });
    test('TC-IT-SAV-148 OBSERVED timeout retry', () async {
      final repo = _ContributionProbe(error: const NetworkApiException());
      final c = ProviderContainer(overrides: [savingGoalsRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(c.dispose);
      final m = c.read(goalMutationProvider.notifier);
      m.setContributionDraft(const ContributionDraft(accountId: 4, amount: '1000000.00'));
      expect(await m.contribute(1), isNull);
      expect(c.read(goalMutationProvider).isOutcomeUnknown, isTrue);
      expect(repo.payloads, hasLength(1));
      expect(c.read(goalMutationProvider).contributionDraft.amount, '1000000.00');
      await m.contribute(1);
      print('Q-SAV-FE-03 requests after retry: ${repo.payloads.length}');
    });
  });
  group('Saving Goals API contracts', () {
    test(
      'strictly unwraps list detail projection reservations and history',
      () async {
        final repo = ApiSavingGoalsRepository(
          _client((o) {
            if (o.path.endsWith('/summary') || o.path.endsWith('/forecast')) {
              return {
                'data': {'goal_id': 1, ..._projection()},
              };
            }
            if (o.path.endsWith('/reservations')) {
              return {
                'data': {
                  'accounts': [_reservation()],
                },
              };
            }
            if (o.path.endsWith('/contributions')) {
              return {
                'data': {
                  'contributions': [_contribution()],
                },
              };
            }
            if (o.path == '/saving-goals/1') {
              return {
                'data': {'goal': _goalJson()},
              };
            }
            return {
              'data': {
                'goals': [_goalJson()],
                'pagination': _pagination(),
              },
            };
          }),
        );
        expect((await repo.getGoals()).items.single.id, 1);
        expect((await repo.getGoal(1)).name, 'New Home');
        expect((await repo.getSummary(1)).savedAmount, '250.00');
        expect(
          (await repo.getForecast(1)).planningStatus,
          GoalPlanningStatus.onTrack,
        );
        expect(
          (await repo.getReservations()).single.availableBalance,
          '800.00',
        );
        expect(
          (await repo.getContributions(1)).single.entryType,
          'CONTRIBUTION',
        );
      },
    );
    test('strictly unwraps contribution release and completion', () async {
      final repo = ApiSavingGoalsRepository(
        _client((o) {
          if (o.path.endsWith('/completion')) {
            return {
              'data': {
                'goal': _goalJson(status: 'COMPLETED'),
                'transactions': [
                  {'transaction_id': 9},
                ],
              },
            };
          }
          if (o.path.endsWith('/releases')) {
            return {
              'data': {
                'release': _contribution(type: 'RELEASE', source: 2),
                'goal_summary': _projection(),
              },
            };
          }
          return {
            'data': {
              'contribution': _contribution(),
              'goal_summary': _projection(),
            },
          };
        }),
      );
      expect((await repo.contribute(1, {})).contribution?.id, 2);
      expect((await repo.release(1, 2, {})).release?.isRelease, isTrue);
      expect(
        (await repo.complete(1, {})).transactions.single['transaction_id'],
        9,
      );
    });
    test('rejects malformed HTTP 200 envelopes', () async {
      final repo = ApiSavingGoalsRepository(
        _client((_) => <String, dynamic>{'data': {}}),
      );
      await expectLater(repo.getGoals(), throwsFormatException);
      await expectLater(repo.getGoal(1), throwsFormatException);
      await expectLater(repo.getSummary(1), throwsFormatException);
      await expectLater(repo.getReservations(), throwsFormatException);
      await expectLater(repo.getContributions(1), throwsFormatException);
      await expectLater(repo.complete(1, {}), throwsFormatException);
    });
    test('parses nullable dates exact decimals and lifecycle states', () {
      final goal = SavingGoal.fromJson(_goalJson(deadline: null));
      expect(goal.deadline, isNull);
      expect(goal.targetAmount, '1000.00');
      expect(goal.summary.progressPercentage, '25.00');
      expect(SavingGoalStatus.parse('CANCELLED'), SavingGoalStatus.cancelled);
      expect(() => SavingGoalStatus.parse('ACTIVE'), throwsFormatException);
    });
    test('draft payloads omit prohibited fields and PATCH changed only', () {
      final original = SavingGoal.fromJson(_goalJson());
      final draft = SavingGoalDraft.fromGoal(original)
          .copyWith(name: 'Updated');
      expect(
        draft.createPayload(),
        isNot(
          anyOf(
            contains('status'),
            contains('goal_id'),
            contains('saved_amount'),
          ),
        ),
      );
      expect(draft.changedPayload(original), {'name': 'Updated'});
      expect(ContributionDraft(accountId: 2, amount: '10.00').payload(), {
        'account_id': 2,
        'amount': '10.00',
      });
      expect(ReleaseDraft(amount: '5.00').payload(), {'amount': '5.00'});
      expect(
        CompletionAllocation(
          accountId: 2,
          categoryId: 3,
          amount: '50.00',
        ).payload(),
        {'account_id': 2, 'category_id': 3, 'amount': '50.00'},
      );
    });
  });
  group('Saving Goals controller safety', () {
    test('pagination deduplicates goal IDs', () async {
      final repo = _FakeRepo(
        pages: {
          1: _page([_goal(1)], 1, 2),
          2: _page([_goal(1), _goal(2)], 2, 2),
        },
      );
      final c = ProviderContainer(
        overrides: [savingGoalsRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(c.dispose);
      await c.read(savingGoalsControllerProvider.notifier).load();
      await c.read(savingGoalsControllerProvider.notifier).loadMore();
      expect(c.read(savingGoalsControllerProvider).items.map((e) => e.id), [
        1,
        2,
      ]);
    });
    test('filter race ignores stale response', () async {
      final a = Completer<SavingGoalPage>(), b = Completer<SavingGoalPage>();
      final repo = _DeferredRepo(a, b);
      final c = ProviderContainer(
        overrides: [savingGoalsRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(c.dispose);
      final controller = c.read(savingGoalsControllerProvider.notifier);
      final old = controller.load();
      final changed = controller.changeFilter(SavingGoalStatus.completed);
      b.complete(_page([_goal(2, status: 'COMPLETED')], 1, 1));
      await changed;
      a.complete(_page([_goal(1)], 1, 1));
      await old;
      expect(c.read(savingGoalsControllerProvider).items.single.id, 2);
    });
    test(
      'validation conflict and timeout preserve drafts without retry',
      () async {
        for (final error in <Object>[
          const ValidationApiException('Invalid', {
            'name': ['Required'],
          }),
          const ConflictApiException('Conflict'),
          const NetworkApiException(),
        ]) {
          final repo = _FakeRepo(error: error);
          final c = ProviderContainer(
            overrides: [savingGoalsRepositoryProvider.overrideWithValue(repo)],
          );
          addTearDown(c.dispose);
          final draft = SavingGoalDraft(
            name: 'Keep me',
            targetAmount: '100.00',
            startDate: DateTime(2026, 11, 12),
          );
          c.read(goalMutationProvider.notifier).setGoalDraft(draft);
          await c.read(goalMutationProvider.notifier).create();
          expect(c.read(goalMutationProvider).goalDraft.name, 'Keep me');
          expect(repo.createCalls, 1);
        }
      },
    );
  });
  testWidgets('contribution joins reservation balances with account identity', (
    tester,
  ) async {
    final account = Account.fromJson({
      'account_id': 4,
      'account_name': 'NGUYEN GIA LINH',
      'account_type': 'REGULAR',
      'bank_name': 'BIDV',
      'bank_account_number': '123456789',
      'initial_balance': '0.00',
      'current_balance': '999999.00',
      'status': 'ACTIVE',
      'created_at': null,
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          savingGoalsRepositoryProvider.overrideWithValue(_FakeRepo()),
          goalReservationsProvider.overrideWith(
            (_) async => [ReservationAccount.fromJson(_reservation())],
          ),
          accountLookupProvider.overrideWith((_) async => {4: account}),
        ],
        child: MaterialApp(
          theme: FinMateTheme.light(),
          home: const GoalContributionScreen(goalId: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('goal-contribution-account-selector')),
    );
    await tester.pumpAndSettle();
    expect(find.text('BIDV · NGUYEN GIA LINH'), findsOneWidget);
    expect(find.text('Regular Account · ••••6789'), findsOneWidget);
    await tester.tap(find.text('BIDV · NGUYEN GIA LINH'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1,000'), findsWidgets);
    expect(find.textContaining('200'), findsWidgets);
    expect(find.textContaining('800'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
  for (final size in const [Size(360, 800), Size(393, 852), Size(412, 917)]) {
    testWidgets(
      'planning entry and goal card fit ${size.width}x${size.height}',
      (tester) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          MaterialApp(
            theme: FinMateTheme.light(),
            home: const FinancialPlanningScreen(),
          ),
        );
        expect(find.byKey(const Key('saving-goals-entry')), findsOneWidget);
        await tester.pumpWidget(
          MaterialApp(
            theme: FinMateTheme.light(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: SavingGoalCard(goal: _goal(1), onTap: () {}),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.text('25.00% saved'), findsOneWidget);
      },
    );
  }
}

ApiClient _client(Map<String, dynamic> Function(RequestOptions) response) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (o, h) => h.resolve(
        Response(requestOptions: o, statusCode: 200, data: response(o)),
      ),
    ),
  );
  return ApiClient(dio);
}

Map<String, dynamic> _projection() => {
  'saved_amount': '250.00',
  'remaining_amount': '750.00',
  'progress_percentage': '25.00',
  'target_reached': false,
  'remaining_days': 30,
  'required_daily_saving': '25.00',
  'planning_status': 'ON_TRACK',
  'forecast_basis': 'Planning only',
  'budget_allocations': <Object>[],
};
Map<String, dynamic> _goalJson({
  int id = 1,
  String status = 'IN_PROGRESS',
  Object? deadline = '2027-01-01',
}) => {
  'goal_id': id,
  'name': 'New Home',
  'target_amount': '1000.00',
  'start_date': '2026-01-01',
  'deadline': deadline,
  'description': null,
  'status': status,
  'summary': {
    ..._projection(),
    'planning_status': status == 'COMPLETED' ? 'COMPLETED' : 'ON_TRACK',
  },
};
Map<String, dynamic> _contribution({
  String type = 'CONTRIBUTION',
  int? source,
}) => {
  'contribution_id': 2,
  'goal_id': 1,
  'account_id': 4,
  'amount': '250.00',
  'contribution_date': '2026-11-12',
  'note': null,
  'entry_type': type,
  'source_contribution_id': source,
};
Map<String, dynamic> _reservation() => {
  'account_id': 4,
  'account_name': 'Cash',
  'current_balance': '1000.00',
  'reserved_balance': '200.00',
  'available_balance': '800.00',
  'reservation_shortfall': '0.00',
};
Map<String, dynamic> _pagination() => {
  'current_page': 1,
  'per_page': 15,
  'total': 1,
  'last_page': 1,
};
SavingGoal _goal(int id, {String status = 'IN_PROGRESS'}) =>
    SavingGoal.fromJson(_goalJson(id: id, status: status));
SavingGoalPage _page(List<SavingGoal> items, int page, int last) =>
    SavingGoalPage(
      items: items,
      pagination: SavingGoalPagination(
        currentPage: page,
        perPage: 15,
        total: items.length,
        lastPage: last,
      ),
    );

class _FakeRepo implements SavingGoalsRepository {
  _FakeRepo({this.pages = const {}, this.error});
  final Map<int, SavingGoalPage> pages;
  final Object? error;
  int createCalls = 0;
  Never _throw() => throw error!;
  @override
  Future<void> cancelGoal(int id) async {
    if (error != null) _throw();
  }

  @override
  Future<GoalCompletionResult> complete(
    int id,
    Map<String, dynamic> payload,
  ) async => GoalCompletionResult(
    goal: _goal(id, status: 'COMPLETED'),
    transactions: const [],
  );
  @override
  Future<GoalMutationResult> contribute(
    int id,
    Map<String, dynamic> payload,
  ) async => GoalMutationResult(
    contribution: GoalContribution.fromJson(_contribution()),
    summary: GoalProjection.fromJson(_projection()),
  );
  @override
  Future<SavingGoal> createGoal(Map<String, dynamic> payload) async {
    createCalls++;
    return error == null ? _goal(1) : _throw();
  }

  @override
  Future<List<GoalContribution>> getContributions(int id) async => [];
  @override
  Future<GoalProjection> getForecast(int id) async => _goal(id).summary;
  @override
  Future<SavingGoal> getGoal(int id) async => _goal(id);
  @override
  Future<SavingGoalPage> getGoals({
    SavingGoalStatus? status,
    int page = 1,
    int perPage = 15,
  }) async => pages[page] ?? _page([], 1, 1);
  @override
  Future<List<ReservationAccount>> getReservations() async => [];
  @override
  Future<GoalProjection> getSummary(int id) async => _goal(id).summary;
  @override
  Future<GoalMutationResult> release(
    int id,
    int contributionId,
    Map<String, dynamic> payload,
  ) async => GoalMutationResult(
    release: GoalContribution.fromJson(
      _contribution(type: 'RELEASE', source: contributionId),
    ),
    summary: _goal(id).summary,
  );
  @override
  Future<SavingGoal> updateGoal(int id, Map<String, dynamic> payload) async =>
      error == null ? _goal(id) : _throw();
}

class _DeferredRepo extends _FakeRepo {
  _DeferredRepo(this.first, this.second);
  final Completer<SavingGoalPage> first, second;
  int calls = 0;
  @override
  Future<SavingGoalPage> getGoals({
    SavingGoalStatus? status,
    int page = 1,
    int perPage = 15,
  }) => calls++ == 0 ? first.future : second.future;
}

class _ContributionProbe extends _FakeRepo {
  _ContributionProbe({super.error});
  final payloads = <Map<String, dynamic>>[];
  final pending = Completer<GoalMutationResult>();
  @override
  Future<GoalMutationResult> contribute(int id, Map<String, dynamic> payload) async {
    payloads.add(Map.of(payload));
    if (error != null) throw error!;
    return pending.future;
  }
}

class _RejectionProbe extends _FakeRepo {
  List<Object>? releaseRequest, completionRequest;
  @override
  Future<GoalMutationResult> release(int id,int contributionId,Map<String,dynamic> payload) async {
    releaseRequest=[id,contributionId,payload];
    throw const ValidationApiException('Exceeds reservation',{'amount':['Exceeds reservation']});
  }
  @override
  Future<GoalCompletionResult> complete(int id,Map<String,dynamic> payload) async {
    completionRequest=[id,payload];
    throw const ValidationApiException('Exceeds reservation',{'expenses':['Exceeds reservation']});
  }
}

class _BudgetRefreshProbe extends BudgetsController {
  int loads=0;
  @override
  Future<void> load() async { loads++; }
}
class _AccountRefreshProbe extends AccountsController {
  int loads=0;
  @override
  Future<void> load({bool refreshSummary=true}) async { loads++; }
}
class _RefreshProbe extends _FakeRepo {
  int? cancelledId, contributedId;
  @override
  Future<void> cancelGoal(int id) async { cancelledId=id; }
  @override
  Future<GoalMutationResult> contribute(int id,Map<String,dynamic> payload) async {
    contributedId=id;
    expect(payload,{'account_id':4,'amount':'100.00'});
    return GoalMutationResult(contribution:GoalContribution.fromJson({..._contribution(),'amount':'100.00'}),summary:GoalProjection.fromJson({..._projection(),'saved_amount':'350.00'}));
  }
  @override
  Future<SavingGoal> getGoal(int id) async => _goal(id,status:cancelledId!=null?'CANCELLED':'IN_PROGRESS');
  @override
  Future<List<ReservationAccount>> getReservations() async => [
    ReservationAccount.fromJson({..._reservation(),
      'reserved_balance':cancelledId!=null?'0.00':contributedId!=null?'300.00':'200.00',
      'available_balance':cancelledId!=null?'1000.00':contributedId!=null?'700.00':'800.00',
    }),
  ];
}

Map<String, dynamic> _savReportResponse(RequestOptions options) {
  final data = switch (options.path) {
    '/reports/overview' => {
      'current_snapshot': {
        'total_current_balance': '3000.00',
        'total_reserved_balance': '500.00',
        'total_available_balance': '2500.00',
      },
    },
    '/reports/categories' => _savReportCategories(),
    '/reports/saving-goals' => {
      'goals': [_savReportGoal()],
    },
    _ => _savReportCashJson(),
  };
  return {'success': true, 'data': data, 'message': 'ok'};
}

Map<String, dynamic> _savReportCashJson({String income = '200.00'}) => {
  'total_income': income,
  'total_expense': '100.00',
  'net_cash_flow': '100.00',
  'future_dated_transactions': 1,
  'time_series': [
    {
      'period': '2026-11-16',
      'income': income,
      'expense': '0.00',
      'net_cash_flow': income,
    },
    {
      'period': '2026-11-17',
      'income': '0.00',
      'expense': '100.00',
      'net_cash_flow': '-100.00',
    },
  ],
};
Map<String, dynamic> _savReportCategories() => {
  'total_amount': '100.00',
  'transaction_count': 2,
  'hierarchy': [
    {
      'category_id': 1,
      'category_name': 'Housing',
      'direct_amount': '60.00',
      'aggregate_amount': '100.00',
      'percentage': '100.00',
      'direct_transaction_count': 1,
      'children': [
        {
          'category_id': 2,
          'category_name': 'Rent',
          'direct_amount': '40.00',
          'aggregate_amount': '40.00',
          'percentage': '40.00',
          'direct_transaction_count': 1,
          'children': <Object>[],
        },
      ],
    },
  ],
  'uncategorized': {
    'amount': '0.00',
    'transaction_count': 0,
    'percentage': '0.00',
  },
};
Map<String, dynamic> _savReportGoal() => {
  'goal_id': 1,
  'name': 'Travel',
  'target_amount': '1000.00',
  'saved_amount': '250.00',
  'remaining_amount': '750.00',
  'progress_percentage': '25.00',
  'target_reached': false,
  'remaining_days': 30,
  'required_daily_saving': '25.00',
  'planning_status': 'ON_TRACK',
  'status': 'IN_PROGRESS',
  'warnings': <Object>[],
  'progress_time_series': <Object>[],
};
CashFlowReport _savReportCash(String income) =>
    CashFlowReport.fromJson(_savReportCashJson(income: income));
OverviewReport _savReportOverview() => OverviewReport.fromJson(
  _savReportResponse(RequestOptions(path: '/reports/overview'))['data']
      as Map<String, dynamic>,
);
CategoryReport _savReportCategory() => CategoryReport.fromJson(_savReportCategories());
SavingGoalsReport _savReportGoals() => SavingGoalsReport.fromJson({
  'goals': [_savReportGoal()],
});

