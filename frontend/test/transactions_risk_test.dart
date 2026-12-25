import 'package:finmate_app/features/budgets/presentation/providers/budgets_controller.dart';
import 'package:finmate_app/features/recurring/presentation/providers/recurring_controller.dart';
import 'package:finmate_app/features/recurring/data/recurring_repository.dart';
import 'package:finmate_app/features/recurring/data/models/recurring_models.dart';
import 'package:finmate_app/features/budgets/data/budgets_repository.dart';
import 'package:finmate_app/features/budgets/data/models/budget.dart';
import 'package:finmate_app/features/budgets/data/models/budget_page.dart';
import 'package:finmate_app/features/accounts/data/models/account_page.dart';
import 'package:finmate_app/features/accounts/data/models/account_summary.dart';
import 'package:finmate_app/features/home/presentation/providers/home_controller.dart';
import 'package:finmate_app/features/reports/presentation/providers/analytics_controller.dart';
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/core/network/api_exception.dart';
import 'package:finmate_app/core/theme/finmate_theme.dart';
import 'package:finmate_app/features/accounts/data/models/account.dart';
import 'package:finmate_app/features/accounts/data/accounts_repository.dart';
import 'package:finmate_app/features/accounts/presentation/providers/accounts_controller.dart';
import 'package:finmate_app/features/categories/data/models/category.dart';
import 'package:finmate_app/features/transactions/data/models/transaction.dart';
import 'package:finmate_app/features/transactions/data/models/transaction_filter.dart';
import 'package:finmate_app/features/transactions/data/models/transaction_page.dart';
import 'package:finmate_app/features/transactions/data/transactions_repository.dart';
import 'package:finmate_app/features/transactions/presentation/providers/transactions_controller.dart';
import 'package:finmate_app/features/transactions/presentation/screens/transaction_detail_screen.dart';
import 'package:finmate_app/features/transactions/presentation/screens/transaction_form_screen.dart';
import 'package:finmate_app/features/transactions/presentation/screens/transactions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  final original = Transaction.fromJson(_json()
    ..['transaction_id'] = 10
    ..['amount'] = '100'
    ..['category_id'] = 12
    ..['location'] = 'HN');
  test('TC-UT-TXN-001 changed amount only', () {
    expect(TransactionDraft.fromTransaction(original).copyWith(amount: '200').changedPayload(original), {'amount': '200'});
  });
  test('TC-UT-TXN-002 clear note', () {
    expect(TransactionDraft.fromTransaction(original).copyWith(note: '').changedPayload(original), {'note': null});
  });
  test('TC-UT-TXN-003 clear location', () {
    expect(TransactionDraft.fromTransaction(original).copyWith(location: '').changedPayload(original), {'location': null});
  });
  test('TC-UT-TXN-004 unchanged edit skips PATCH', () async {
    final repo = _FakeRepository(mutationError: StateError('unexpected PATCH'));
    final c = ProviderContainer(overrides: [transactionsRepositoryProvider.overrideWithValue(repo)]);
    addTearDown(c.dispose);
    final m = c.read(transactionMutationProvider.notifier)..startEdit(original);
    expect((await m.edit(original))?.transaction, same(original));
  });
  test('TC-UT-TXN-005 editing preserves pending state', () async {
    final repo = _PendingRepository();
    final c = ProviderContainer(overrides: [transactionsRepositoryProvider.overrideWithValue(repo)]);
    addTearDown(c.dispose);
    final m = c.read(transactionMutationProvider.notifier)..startEdit(original);
    final pending = m.create();
    final before = c.read(transactionMutationProvider).isSubmitting;
    m.updateDraft(c.read(transactionMutationProvider).draft.copyWith(amount: '200'));
    final after = c.read(transactionMutationProvider).isSubmitting;
    repo.pending.completeError(const NetworkApiException());
    await pending;
    expect(before, isTrue);
    expect(after, isTrue);
  });
  test('TC-UT-TXN-006 retry page after network failure', () async {
    final repo = _RetryRepository();
    final c = ProviderContainer(overrides: [transactionsRepositoryProvider.overrideWithValue(repo)]);
    addTearDown(c.dispose);
    final m = c.read(transactionsControllerProvider.notifier);
    await m.load();
    await m.loadMore();
    expect(c.read(transactionsControllerProvider).items.map((e)=>e.id), [10]);
    expect(c.read(transactionsControllerProvider).isLoadingMore, isFalse);
    await m.loadMore();
    expect(c.read(transactionsControllerProvider).items.map((e)=>e.id), [10,11]);
  });
  for (final entry in [
    (249, TransactionType.income, '100000', 11, null),
    (250, TransactionType.expense, '100000', 12, null),
    (251, TransactionType.transfer, '100000', null, 2),
    (252, TransactionType.expense, '0.01', 12, null),
  ]) {
    test('TC-IT-TXN-${entry.$1} draft to HTTP contract', () async {
      RequestOptions? request;
      final draft = TransactionDraft(type: entry.$2, amount: entry.$3,
        accountId: 1, categoryId: entry.$4, destinationAccountId: entry.$5,
        date: DateTime(2026,12,20));
      final repo = ApiTransactionsRepository(_client((options) {
        request = options;
        return {'success':true,'data':{'transaction':_json()
          ..['transaction_type']=entry.$2.wireValue
          ..['amount']=entry.$3
          ..['category_id']=entry.$4
          ..['destination_account_id']=entry.$5}};
      }));
      final result = await repo.createTransaction(draft.createPayload());
      expect(request!.method,'POST');
      expect(request!.path,endsWith('/transactions'));
      expect(request!.data, {
        'transaction_type':entry.$2.wireValue,'amount':entry.$3,
        'account_id':1,'transaction_date':BusinessDate.serialize(DateTime(2026,12,20)),
        if(entry.$4!=null) 'category_id':entry.$4,
        if(entry.$5!=null) 'destination_account_id':entry.$5,
      });
      expect(result.transaction.amount,entry.$3);
      expect(result.transaction.type,entry.$2);
    });
  }

  for (final entry in [(253,'0'),(254,'0.001'),(277,'')]) {
    testWidgets('TC-IT-TXN-${entry.$1} invalid amount blocks POST', (tester) async {
      final repo = _RecordingRepository();
      await _mountForm(tester, repo);
      final c = ProviderScope.containerOf(tester.element(find.byType(TransactionFormScreen)));
      c.read(transactionMutationProvider.notifier).updateDraft(TransactionDraft(
        amount: entry.$2, accountId: 1, categoryId: 3, date: DateTime(2026,12,20)));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('transaction-amount')), entry.$2);
      await tester.pumpAndSettle();
      await _saveForm(tester, 'Save Expense');
      expect(repo.posts, isEmpty);
      await tester.scrollUntilVisible(find.byKey(const Key('transaction-amount')), -200,
        scrollable: find.descendant(of: find.byKey(const Key('transaction-form-scroll')), matching: find.byType(Scrollable)).first);
      expect(find.text('Enter a positive amount with up to 2 decimal places.'), findsOneWidget);
      expect(c.read(transactionMutationProvider).draft.accountId, 1);
      expect(c.read(transactionMutationProvider).draft.categoryId, 3);
    });
  }
  for (final id in [256,257,258]) {
    testWidgets('TC-IT-TXN-$id required reference blocks POST', (tester) async {
      final repo = _RecordingRepository();
      await _mountForm(tester, repo);
      final c = ProviderScope.containerOf(tester.element(find.byType(TransactionFormScreen)));
      c.read(transactionMutationProvider.notifier).updateDraft(TransactionDraft(
        type: id == 258 ? TransactionType.transfer : TransactionType.expense,
        amount:'100000', accountId:id == 256 ? null : 1,
        categoryId:id == 256 ? 3 : null, date:DateTime(2026,12,20)));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('transaction-amount')), '100000');
      await tester.pumpAndSettle();
      await _saveForm(tester, id == 258 ? 'Save Transfer' : 'Save Expense');
      expect(repo.posts,isEmpty);
      expect(find.text('Complete all required fields.'),findsOneWidget);
    });
  }
  testWidgets('TC-IT-TXN-255 amount above maximum does not report success', (tester) async {
    final repo = _RecordingRepository(mutationError: const ValidationApiException('Invalid', {'amount':['Too large']}));
    await _mountForm(tester,repo);
    final c = ProviderScope.containerOf(tester.element(find.byType(TransactionFormScreen)));
    c.read(transactionMutationProvider.notifier).updateDraft(TransactionDraft(
      amount:'10000000000000',accountId:1,categoryId:3,date:DateTime(2026,12,20)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('transaction-amount')), '10000000000000');
    await tester.pumpAndSettle();
    await _saveForm(tester,'Save Expense');
    expect(find.byType(TransactionFormScreen),findsOneWidget);
    expect(c.read(transactionMutationProvider).draft.amount,'10000000000000');
    if(repo.posts.isNotEmpty) {
      expect(repo.posts.single['amount'],'10000000000000');
      expect(c.read(transactionMutationProvider).validationErrors['amount'],isNotEmpty);
    }
  });

  testWidgets('TC-IT-TXN-259 switching type clears category', (tester) async {
    final repo = _RecordingRepository();
    await _mountForm(tester,repo);
    final c = ProviderScope.containerOf(tester.element(find.byType(TransactionFormScreen)));
    c.read(transactionMutationProvider.notifier).updateDraft(TransactionDraft(
      accountId:1,categoryId:3,amount:'100000',date:DateTime(2026,12,20)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Income'));
    await tester.pumpAndSettle();
    expect(c.read(transactionMutationProvider).draft.categoryId,isNull);
    await tester.tap(find.byKey(const Key('transaction-category-selector')));
    await tester.pumpAndSettle();
    expect(find.text('Salary'),findsOneWidget);
    expect(find.text('Food'),findsNothing);
  });
  test('TC-IT-TXN-262 edit amount PATCH contract', () async {
    RequestOptions? request;
    final repo = ApiTransactionsRepository(_client((options) {
      request = options;
      return {'success':true,'data':{'transaction':_json()
        ..['transaction_id']=10..['amount']='200'}};
    }));
    final result = await repo.updateTransaction(original.id,
      TransactionDraft.fromTransaction(original).copyWith(amount:'200').changedPayload(original));
    expect(request!.method,'PATCH');
    expect(request!.path,endsWith('/transactions/10'));
    expect(request!.data,{'amount':'200'});
    expect(result.transaction.id,10);
    expect(result.transaction.amount,'200');
  });
  test('TC-IT-TXN-263 duplicate pending submission controller repository', () async {
    final repo = _CountingPendingRepository();
    final c = ProviderContainer(overrides:[transactionsRepositoryProvider.overrideWithValue(repo)]);
    addTearDown(c.dispose);
    final m = c.read(transactionMutationProvider.notifier);
    m.updateDraft(TransactionDraft(amount:'100000',accountId:1,categoryId:12,date:DateTime(2026,12,20)));
    final first = m.create();
    m.updateDraft(c.read(transactionMutationProvider).draft.copyWith(amount:'200000'));
    final second = m.create();
    final count = repo.calls;
    repo.pending.completeError(const NetworkApiException());
    await Future.wait([first,second]);
    expect(count,1);
  });
  testWidgets('TC-IT-TXN-264 network ambiguity retains form', (tester) async {
    final repo = _RecordingRepository(mutationError:const NetworkApiException());
    await _mountForm(tester,repo);
    final c = ProviderScope.containerOf(tester.element(find.byType(TransactionFormScreen)));
    c.read(transactionMutationProvider.notifier).updateDraft(TransactionDraft(
      accountId:1,categoryId:3,amount:'100000',date:DateTime(2026,12,20)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('transaction-amount')),'100000');
    await tester.pumpAndSettle();
    await _saveForm(tester,'Save Expense');
    expect(repo.posts.length,1);
    expect(c.read(transactionMutationProvider).draft.amount,'100000');
    expect(c.read(transactionMutationProvider).isOutcomeUnknown,isTrue);
    expect(find.byType(TransactionFormScreen),findsOneWidget);
    await tester.drag(find.byKey(const Key('transaction-form-scroll')), const Offset(0, 1200));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('transaction-form-error')),findsOneWidget);
    expect(find.textContaining('The result is not confirmed'),findsOneWidget);
  });

  for (final id in [265,266,267,276]) {
    testWidgets('TC-IT-TXN-$id cancel confirmation and outcome', (tester) async {
      final repo = _CancelRepository(reject: id == 267 || id == 276, goal: id == 276);
      await tester.pumpWidget(ProviderScope(overrides:[
        transactionsRepositoryProvider.overrideWithValue(repo),
        transactionLookupsProvider.overrideWith((_) async => _lookups()),
      ],child:MaterialApp(theme:FinMateTheme.light(),home:const TransactionDetailScreen(transactionId:10))));
      await tester.pumpAndSettle();
      final cancel = find.text('Cancel Transaction');
      await tester.ensureVisible(cancel);
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      expect(find.text('Cancel This Transaction?'),findsOneWidget);
      expect(repo.cancelledIds,isEmpty);
      await tester.tap(id == 265 ? find.text('Keep Transaction') : find.descendant(of: find.byType(AlertDialog), matching: find.widgetWithText(FilledButton,'Cancel Transaction')));
      await tester.pumpAndSettle();
      if(id == 265) {
        expect(repo.cancelledIds,isEmpty);
        expect(find.text('EXPENSE · COMPLETED'),findsOneWidget);
      } else {
        expect(repo.cancelledIds,[10]);
        if(id == 266) {
          expect(find.text('EXPENSE · CANCELLED'),findsOneWidget);
          expect(find.text('Edit Transaction'),findsNothing);
          expect(find.text('Cancel Transaction'),findsNothing);
        } else {
          expect(find.text('Couldn’t Cancel Transaction'),findsOneWidget);
          expect(find.text('EXPENSE · COMPLETED'),findsOneWidget);
          expect(find.text('Transaction cancelled.'),findsNothing);
        }
      }
    });
  }
  test('TC-IT-TXN-274 combined filter HTTP query and response order', () async {
    RequestOptions? request;
    final repo = ApiTransactionsRepository(_client((options) {
      request = options;
      return {'success':true,'data':{
        'transactions':[_json()..['transaction_id']=10..['amount']='100',_json()..['transaction_id']=11..['amount']='200'],
        'pagination':{'current_page':1,'per_page':15,'total':2,'last_page':1}
      }};
    }));
    final result = await repo.getTransactions(TransactionFilter(
      type:TransactionType.expense,status:TransactionStatus.completed,accountId:1,categoryId:12,
      dateFrom:DateTime(2026,12,20),dateTo:DateTime(2026,12,20),sort:'amount',direction:'asc'),1);
    expect(request!.method,'GET');
    expect(request!.path,endsWith('/transactions'));
    expect(request!.queryParameters,{'type':'EXPENSE','status':'COMPLETED','account_id':1,'category_id':12,
      'date_from':'2026-12-19T17:00:00.000Z','date_to':'2026-12-20T16:59:59.999999Z',
      'sort':'amount','direction':'asc','page':1,'per_page':15});
    expect(result.items.map((e)=>e.id),[10,11]);
  });
  test('TC-IT-TXN-275 empty filtered list clears previous items', () async {
    final repo = _FilterRepository();
    final c = ProviderContainer(overrides:[transactionsRepositoryProvider.overrideWithValue(repo)]);
    addTearDown(c.dispose);
    final m = c.read(transactionsControllerProvider.notifier);
    await m.load();
    expect(c.read(transactionsControllerProvider).items.single.id,10);
    await m.changeFilter(const TransactionFilter(type:TransactionType.income));
    expect(c.read(transactionsControllerProvider).items,isEmpty);
    expect(repo.lastPage,1);
  });

  test('TC-IT-TXN-271 editing source refreshes both account details', () async {
    final accounts = _BalanceRepository();
    final repo = _MoveRepository(accounts);
    final c = ProviderContainer(overrides:[
      accountsRepositoryProvider.overrideWithValue(accounts),
      transactionsRepositoryProvider.overrideWithValue(repo),
    ]);
    addTearDown(c.dispose);
    c.listen(accountDetailProvider(1), (_,__) {});
    c.listen(accountDetailProvider(2), (_,__) {});
    expect((await c.read(accountDetailProvider(1).future)).currentBalance,'900');
    expect((await c.read(accountDetailProvider(2).future)).currentBalance,'500');
    final m = c.read(transactionMutationProvider.notifier)..startEdit(original);
    m.updateDraft(c.read(transactionMutationProvider).draft.copyWith(accountId:2));
    expect(await m.edit(original),isNotNull);
    await c.pump();
    final a = await c.read(accountDetailProvider(1).future);
    final b = await c.read(accountDetailProvider(2).future);
    expect(repo.patch,{'account_id':2});
    expect(b.currentBalance,'400');
    expect(a.currentBalance,'1000');
    expect(accounts.reads.where((id)=>id==1).length,greaterThanOrEqualTo(2));
    expect(accounts.reads.where((id)=>id==2).length,greaterThanOrEqualTo(2));
  });
  testWidgets('TC-IT-TXN-269 future detail notice and fields', (tester) async {
    final repo = _FutureDetailRepository();
    await tester.pumpWidget(ProviderScope(overrides:[
      transactionsRepositoryProvider.overrideWithValue(repo),
      transactionLookupsProvider.overrideWith((_) async => _lookups()),
    ],child:MaterialApp(theme:FinMateTheme.light(),home:const TransactionDetailScreen(transactionId:10))));
    await tester.pumpAndSettle();
    expect(find.text('Future-Dated · One-Time Transaction'),findsOneWidget);
    expect(find.textContaining('balance',findRichText:true),findsWidgets);
    expect(find.text('Lunch'),findsOneWidget);
    expect(find.text('View Recurring Occurrence'),findsNothing);
    await tester.ensureVisible(find.text('#10'));
    expect(find.text('HN'),findsOneWidget);
    expect(find.text('Cash'),findsOneWidget);
    expect(find.text('Food'),findsOneWidget);
  });

  testWidgets('TC-IT-TXN-260 transfer destination excludes changed source', (tester) async {
    final repo = _RecordingRepository();
    await _mountForm(tester,repo);
    final c = ProviderScope.containerOf(tester.element(find.byType(TransactionFormScreen)));
    c.read(transactionMutationProvider.notifier).updateDraft(TransactionDraft(
      type:TransactionType.transfer,accountId:1,destinationAccountId:2,
      amount:'100000',date:DateTime(2026,12,20)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('account-selector-source-account')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Account C').last);
    await tester.pumpAndSettle();
    final draft=c.read(transactionMutationProvider).draft;
    expect(draft.accountId,3);
    expect(draft.destinationAccountId,2);
    final destination=find.byKey(const Key('account-selector-destination-account'));
    await tester.ensureVisible(destination);
    await tester.tap(destination);
    await tester.pumpAndSettle();
    final menu=find.byType(DropdownMenuItem<int>);
    expect(tester.widgetList<DropdownMenuItem<int>>(find.descendant(of: find.byKey(const Key('account-selector-destination-account')), matching: menu)).map((e)=>e.value),isNot(contains(3)));
    expect(find.text('Account C').hitTestable(),findsNothing);
    expect(find.text('Cash'),findsWidgets);
    expect(repo.posts,isEmpty);
  });
  testWidgets('TC-IT-TXN-261 inactive account unavailable', (tester) async {
    final repo=_RecordingRepository();
    await _mountForm(tester,repo);
    await tester.tap(find.byKey(const Key('account-selector-source-account')));
    await tester.pumpAndSettle();
    expect(find.text('Account D'),findsNothing);
    expect(find.text('Cash'),findsWidgets);
    await tester.tap(find.text('Cash').last);
    await tester.pumpAndSettle();
    final c=ProviderScope.containerOf(tester.element(find.byType(TransactionFormScreen)));
    expect(c.read(transactionMutationProvider).draft.accountId,1);
  });

  testWidgets('TC-IT-TXN-268 goal completion edit rejected', (tester) async {
    final repo=_RejectedEditRepository();
    final original=await repo.getTransaction(10);
    await tester.pumpWidget(ProviderScope(overrides:[
      transactionsRepositoryProvider.overrideWithValue(repo),
      transactionLookupsProvider.overrideWith((_) async => _lookups()),
    ],child:MaterialApp(theme:FinMateTheme.light(),home:TransactionFormScreen(transaction:original))));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('transaction-amount')),'200');
    await tester.pumpAndSettle();
    await _saveForm(tester,'Save Changes');
    expect(repo.patches,[{'amount':'200'}]);
    expect(find.byType(TransactionFormScreen),findsOneWidget);
    final c=ProviderScope.containerOf(tester.element(find.byType(TransactionFormScreen)));
    expect(c.read(transactionMutationProvider).error,isA<ConflictApiException>());
    expect(c.read(transactionMutationProvider).draft.amount,'200');
  });
  testWidgets('TC-IT-TXN-270 reservation warning before returning to list', (tester) async {
    final repo=_WarningRepository();
    final router=GoRouter(initialLocation:'/transactions/new',routes:[
      GoRoute(path:'/transactions/new',builder:(_,__)=>const TransactionFormScreen()),
      GoRoute(path:'/transactions',builder:(_,__)=>const Scaffold(body:Text('Transaction list'))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(overrides:[
      transactionsRepositoryProvider.overrideWithValue(repo),
      transactionLookupsProvider.overrideWith((_) async => _lookups()),
    ],child:MaterialApp.router(theme:FinMateTheme.light(),routerConfig:router)));
    await tester.pumpAndSettle();
    final c=ProviderScope.containerOf(tester.element(find.byType(TransactionFormScreen)));
    c.read(transactionMutationProvider.notifier).updateDraft(TransactionDraft(
      accountId:1,categoryId:3,amount:'100000',date:DateTime(2026,12,20)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('transaction-amount')),'100000');
    await tester.pumpAndSettle();
    await _saveForm(tester,'Save Expense');
    await tester.pumpAndSettle();
    expect(find.text('Reservation Shortfall Warning'),findsOneWidget);
    expect(find.text('Account #1'),findsOneWidget);
    expect(find.textContaining('Current'),findsWidgets);
    expect(find.textContaining('Reserved'),findsWidgets);
    expect(find.textContaining('Available'),findsWidgets);
    expect(find.text('Transaction list'),findsNothing);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Transaction list'),findsOneWidget);
    expect(repo.posts.length,1);
  });

  for(final linked in [false,true]) {
    test('TC-IT-TXN-${linked?273:272} cancellation refreshes related state', () async {
      final repo=_RefreshCancelRepository(linked);
      final accounts=_BalanceRepository();
      final budgets=_RefreshBudgetRepository(repo);
      final recurring=_RefreshRecurringRepository(repo);
      final c=ProviderContainer(overrides:[
        transactionsRepositoryProvider.overrideWithValue(repo),
        accountsRepositoryProvider.overrideWithValue(accounts),
        budgetsRepositoryProvider.overrideWithValue(budgets),
        recurringRepositoryProvider.overrideWithValue(recurring),
      ]);
      addTearDown(c.dispose);
      c.listen(transactionDetailProvider(10),(_,__){});
      c.listen(accountDetailProvider(1),(_,__){});
      final original=await c.read(transactionDetailProvider(10).future);
      await c.read(accountDetailProvider(1).future);
      await c.read(transactionsControllerProvider.notifier).load();
      await c.read(budgetsControllerProvider.notifier).load();
      c.listen(budgetSummaryProvider(1),(_,__){});
      expect((await c.read(budgetSummaryProvider(1).future)).spentAmount,'100');
      if(linked){
        c.listen(recurringOccurrenceProvider(7),(_,__){});
        expect((await c.read(recurringOccurrenceProvider(7).future)).status.name.toUpperCase(),'CONFIRMED');
      }
      final home=c.read(homeRefreshSignalProvider);
      final report=c.read(reportRefreshSignalProvider);
      expect(original.isCancelled,isFalse);
      if(linked) expect(original.recurringOccurrenceId,7);
      expect(await c.read(transactionMutationProvider.notifier).cancel(original),isTrue);
      await c.pump();
      expect(repo.cancelledIds,[10]);
      expect((await c.read(transactionDetailProvider(10).future)).isCancelled,isTrue);
      expect(c.read(transactionsControllerProvider).items.single.isCancelled,isTrue);
      expect(repo.detailReads,greaterThanOrEqualTo(2));
      expect(repo.listReads,greaterThanOrEqualTo(2));
      expect(accounts.reads.where((id)=>id==1).length,greaterThanOrEqualTo(2));
      expect(budgets.reads,greaterThanOrEqualTo(2));
      expect((await c.read(budgetSummaryProvider(1).future)).spentAmount,'0');
      if(linked){
        expect((await c.read(recurringOccurrenceProvider(7).future)).status.name.toUpperCase(),'PENDING');
        expect(recurring.reads,greaterThanOrEqualTo(2));
      }
      expect(c.read(homeRefreshSignalProvider),home+1);
      expect(c.read(reportRefreshSignalProvider),isNot(same(report)));
    });
  }

}
class _PendingRepository extends _FakeRepository {
  final pending = Completer<TransactionMutationResult>();
  @override
  Future<TransactionMutationResult> createTransaction(Map<String,dynamic> payload) => pending.future;
}
class _RetryRepository extends _FakeRepository {
  int attempts = 0;
  @override
  Future<TransactionPage> getTransactions(TransactionFilter filter, int page) async {
    if (page == 1) return _page([_transaction(10)], last: 2);
    if (attempts++ == 0) throw const NetworkApiException();
    return _page([_transaction(11)], page: 2, last: 2);
  }
}
ApiClient _client(Map<String, dynamic> Function(RequestOptions) data) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) => handler.resolve(
          Response(
            requestOptions: options,
            statusCode: options.method == 'POST' ? 201 : 200,
            data: data(options),
          ),
        ),
      ),
    );
  return ApiClient(dio);
}

Map<String, dynamic> _json() => {
  'transaction_id': 7,
  'account_id': 1,
  'category_id': 3,
  'transaction_type': 'EXPENSE',
  'amount': '685000.49',
  'transaction_date': '2026-10-28T00:00:00.000000Z',
  'note': 'Lunch',
  'location': null,
  'image': null,
  'destination_account_id': null,
  'status': 'COMPLETED',
};

Transaction _transaction(
  int id, {
  TransactionType type = TransactionType.expense,
  TransactionStatus status = TransactionStatus.completed,
}) => Transaction.fromJson(
  _json()
    ..['transaction_id'] = id
    ..['transaction_type'] = type.wireValue
    ..['status'] = status.wireValue
    ..['category_id'] = type == TransactionType.transfer ? null : 3
    ..['destination_account_id'] = type == TransactionType.transfer ? 2 : null,
);

TransactionPage _page(List<Transaction> items, {int page = 1, int last = 1}) =>
    TransactionPage(
      items: items,
      pagination: TransactionPagination(
        currentPage: page,
        perPage: 15,
        total: items.length,
        lastPage: last,
      ),
    );

class _FakeRepository implements TransactionsRepository {
  _FakeRepository({this.pages = const {}, this.mutationError});
  final Map<int, TransactionPage> pages;
  final Object? mutationError;
  final List<int> cancelledIds = [];
  @override
  Future<TransactionPage> getTransactions(
    TransactionFilter filter,
    int page,
  ) async => pages[page] ?? _page([]);
  @override
  Future<Transaction> getTransaction(int id) async => _transaction(id);
  @override
  Future<TransactionMutationResult> createTransaction(
    Map<String, dynamic> payload,
  ) async {
    if (mutationError != null) throw mutationError!;
    return TransactionMutationResult(transaction: _transaction(9));
  }

  @override
  Future<TransactionMutationResult> updateTransaction(
    int id,
    Map<String, dynamic> payload,
  ) async {
    if (mutationError != null) throw mutationError!;
    return TransactionMutationResult(transaction: _transaction(id));
  }

  @override
  Future<void> cancelTransaction(int id) async {
    cancelledIds.add(id);
    if (mutationError != null) throw mutationError!;
  }
}

class _DeferredRepository extends _FakeRepository {
  _DeferredRepository(this.first, this.second);
  final Completer<TransactionPage> first;
  final Completer<TransactionPage> second;
  var calls = 0;
  @override
  Future<TransactionPage> getTransactions(TransactionFilter filter, int page) =>
      calls++ == 0 ? first.future : second.future;
}

TransactionLookups _lookups() => TransactionLookups(
  accounts: {
    1: Account.fromJson({
      'account_id': 1,
      'account_name': 'Cash',
      'account_type': 'CASH',
      'bank_name': null,
      'bank_account_number': null,
      'initial_balance': '0.00',
      'current_balance': '100.00',
      'status': 'ACTIVE',
      'created_at': null,
    }),
    2: Account.fromJson({
      'account_id': 2,
      'account_name': 'Savings',
      'account_type': 'SAVINGS',
      'bank_name': 'Bank',
      'bank_account_number': '123',
      'initial_balance': '0.00',
      'current_balance': '100.00',
      'status': 'ACTIVE',
      'created_at': null,
    }),
    for(final id in [3,4]) id: Account.fromJson({
      'account_id':id,'account_name':id==3?'Account C':'Account D','account_type':'CASH',
      'initial_balance':'100','current_balance':'100','status':id==3?'ACTIVE':'INACTIVE',
    }),
  },
  categories: {
    3: Category.fromJson({
      'category_id': 3,
      'category_name': 'Food',
      'category_type': 'EXPENSE',
      'icon': 'food',
      'need_type': 'ESSENTIAL',
      'status': 'ACTIVE',
      'parent_category_id': null,
      'is_available_for_transactions': true,
      'children': [
        {
          'category_id': 5,
          'category_name': 'Dining Out',
          'category_type': 'EXPENSE',
          'icon': 'food',
          'need_type': 'WANT',
          'status': 'ACTIVE',
          'parent_category_id': 3,
          'is_available_for_transactions': true,
          'children': [],
        },
      ],
    }),
    5: Category.fromJson({
      'category_id': 5,
      'category_name': 'Dining Out',
      'category_type': 'EXPENSE',
      'icon': 'food',
      'need_type': 'WANT',
      'status': 'ACTIVE',
      'parent_category_id': 3,
      'is_available_for_transactions': true,
      'children': [],
    }),
    4: Category.fromJson({
      'category_id': 4,
      'category_name': 'Salary',
      'category_type': 'INCOME',
      'icon': 'saving',
      'need_type': null,
      'status': 'ACTIVE',
      'parent_category_id': null,
      'is_available_for_transactions': true,
      'children': [],
    }),
  },
);

class _RecordingRepository extends _FakeRepository {
  _RecordingRepository({super.mutationError});
  final posts = <Map<String,dynamic>>[];
  @override
  Future<TransactionMutationResult> createTransaction(Map<String,dynamic> payload) {
    posts.add(Map.of(payload));
    return super.createTransaction(payload);
  }
}
Future<void> _mountForm(WidgetTester tester, _RecordingRepository repo) async {
  await tester.pumpWidget(ProviderScope(overrides:[
    transactionsRepositoryProvider.overrideWithValue(repo),
    transactionLookupsProvider.overrideWith((_) async => _lookups()),
  ],child:MaterialApp(theme:FinMateTheme.light(),home:const TransactionFormScreen())));
  await tester.pumpAndSettle();
}
Future<void> _saveForm(WidgetTester tester,String label) async {
  await tester.drag(find.byKey(const Key('transaction-form-scroll')),const Offset(0,-700));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pump();
  await tester.pump(const Duration(milliseconds:300));
}

class _CountingPendingRepository extends _PendingRepository {
  int calls = 0;
  @override
  Future<TransactionMutationResult> createTransaction(Map<String,dynamic> payload) {
    calls++;
    return super.createTransaction(payload);
  }
}

class _CancelRepository extends _FakeRepository {
  _CancelRepository({required this.reject,required this.goal});
  final bool reject,goal;
  bool cancelled = false;
  @override
  Future<Transaction> getTransaction(int id) async => Transaction.fromJson(_json()
    ..['transaction_id']=id
    ..['saving_goal_id']=goal?7:null
    ..['status']=cancelled?'CANCELLED':'COMPLETED');
  @override
  Future<void> cancelTransaction(int id) async {
    cancelledIds.add(id);
    if(reject) throw const ConflictApiException('Cancellation rejected');
    cancelled=true;
  }
}
class _FilterRepository extends _FakeRepository {
  int? lastPage;
  @override
  Future<TransactionPage> getTransactions(TransactionFilter filter,int page) async {
    lastPage=page;
    return _page(filter.type==TransactionType.income?[]:[_transaction(10)]);
  }
}

class _BalanceRepository implements AccountsRepository {
  bool moved=false;
  final reads=<int>[];
  @override
  Future<Account> getAccount(int id) async {
    reads.add(id);
    return Account.fromJson({
      'account_id':id,'account_name':'Account $id','account_type':'CASH',
      'initial_balance':'1000','current_balance':id==1?(moved?'1000':'900'):(moved?'400':'500'),
      'status':'ACTIVE',
    });
  }
  @override
  Future<AccountPage> getAccounts({required AccountsFilter filter,required int page,int perPage=15}) async {
    return AccountPage(accounts:[],pagination:AccountPagination(currentPage:page,perPage:perPage,total:0,lastPage:1));
  }
  @override
  Future<AccountSummary> getSummary() async => const AccountSummary(totalBalance:'1400',activeTotalBalance:'1400',allTotalBalance:'1400',cashBalance:'1400',bankBalance:'0',accountsCount:2,allAccountsCount:2);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
class _MoveRepository extends _FakeRepository {
  _MoveRepository(this.accounts);
  final _BalanceRepository accounts;
  Map<String,dynamic>? patch;
  @override
  Future<TransactionMutationResult> updateTransaction(int id,Map<String,dynamic> payload) async {
    patch=Map.of(payload);
    accounts.moved=true;
    return TransactionMutationResult(transaction:Transaction.fromJson(_json()
      ..['transaction_id']=id..['account_id']=2..['category_id']=12..['amount']='100'..['location']='HN'));
  }
}
class _FutureDetailRepository extends _FakeRepository {
  @override
  Future<Transaction> getTransaction(int id) async => Transaction.fromJson(_json()
    ..['transaction_id']=id..['amount']='100'..['location']='HN'
    ..['transaction_date']=DateTime.now().toUtc().add(const Duration(days:30)).toIso8601String());
}

class _RejectedEditRepository extends _FakeRepository {
  final patches=<Map<String,dynamic>>[];
  @override
  Future<Transaction> getTransaction(int id) async => Transaction.fromJson(_json()
    ..['transaction_id']=id..['saving_goal_id']=7..['amount']='100');
  @override
  Future<TransactionMutationResult> updateTransaction(int id,Map<String,dynamic> payload) async {
    patches.add(Map.of(payload));
    throw const ConflictApiException('Saving goal completion cannot be edited');
  }
}
class _WarningRepository extends _RecordingRepository {
  @override
  Future<TransactionMutationResult> createTransaction(Map<String,dynamic> payload) async {
    posts.add(Map.of(payload));
    return TransactionMutationResult(transaction:_transaction(10),warnings:[
      ReservationWarning.fromJson({
        'account_id':1,'current_balance':'200000','reserved_balance':'600000',
        'available_balance':'-400000','reservation_shortfall':'400000',
      }),
    ]);
  }
}

class _RefreshCancelRepository extends _FakeRepository {
  _RefreshCancelRepository(this.linked);
  final bool linked;
  bool cancelled=false;
  int detailReads=0,listReads=0;
  Transaction get value=>Transaction.fromJson(_json()
    ..['transaction_id']=10..['status']=cancelled?'CANCELLED':'COMPLETED'
    ..['recurring_occurrence_id']=linked?7:null);
  @override
  Future<Transaction> getTransaction(int id) async {detailReads++;return value;}
  @override
  Future<TransactionPage> getTransactions(TransactionFilter filter,int page) async {listReads++;return _page([value]);}
  @override
  Future<void> cancelTransaction(int id) async {cancelledIds.add(id);cancelled=true;}
}

class _RefreshBudgetRepository implements BudgetsRepository {
 _RefreshBudgetRepository(this.repo);
 final _RefreshCancelRepository repo;
 int reads=0;
 @override
 Future<BudgetSummary> getSummary(int id) async => BudgetSummary(limitAmount:'1000',spentAmount:repo.cancelled?'0':'100',remainingAmount:repo.cancelled?'1000':'900',usagePercentage:repo.cancelled?'0':'10',warningStatus:BudgetWarningStatus.normal,totalGoalAllocation:'0',effectiveBudget:'1000',remainingEffectiveBudget:repo.cancelled?'1000':'900',remainingBudgetDays:10,dailySpendingCapacity:null,goalAllocations:[],goalAllocationHistoricalSnapshot:null,planningWarnings:[]);
 @override
 Future<BudgetPage> getBudgets({BudgetStatus? status,int page=1,int perPage=15}) async {
 reads++;
 return BudgetPage(items:[Budget(id:1,name:'December',limitAmount:'1000',startDate:DateTime(2026,12,1),endDate:DateTime(2026,12,31),alertThreshold:'80',status:BudgetStatus.active,summary:await getSummary(1))],pagination:BudgetPagination(currentPage:page,perPage:perPage,total:1,lastPage:1));
 }
 @override
 dynamic noSuchMethod(Invocation invocation)=>super.noSuchMethod(invocation);
}

class _RefreshRecurringRepository implements RecurringRepository {
 _RefreshRecurringRepository(this.repo);
 final _RefreshCancelRepository repo;
 int reads=0;
 @override
 Future<RecurringOccurrence> occurrence(int id) async {
 reads++;
 return RecurringOccurrence.fromJson({'occurrence_id':id,'schedule_id':1,'occurrence_date':'2026-12-20','status':repo.cancelled?'PENDING':'CONFIRMED','display_state':repo.cancelled?'PENDING':'CONFIRMED','name':'Rent','transaction_type':'EXPENSE','amount':'100','account_id':1,'category_id':3,'schedule_revision':1});
 }
 @override
 Future<RecurringPage<RecurringOccurrence>> occurrences({int page=1,String? state,int? scheduleId}) async => RecurringPage([await occurrence(7)],RecurringPagination(page,15,1,1));
 @override
 Future<RecurringPage<RecurringSchedule>> schedules({int page=1,String? status}) async => RecurringPage([],RecurringPagination(page,15,0,1));
 @override
 dynamic noSuchMethod(Invocation invocation)=>super.noSuchMethod(invocation);
}
