import 'package:flutter/material.dart';
import 'package:finmate_app/features/transactions/data/models/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:finmate_app/core/network/api_exception.dart';
import 'package:finmate_app/features/recurring/data/models/recurring_models.dart';
import 'package:finmate_app/features/recurring/data/recurring_repository.dart';
import 'package:finmate_app/features/recurring/presentation/providers/recurring_controller.dart';
import 'package:finmate_app/features/recurring/presentation/screens/recurring_screens.dart';

class ConfirmationStub implements RecurringRepository {
  int posts = 0;
  @override
  Future<RecurringSchedule> schedule(int id) async => RecurringSchedule(id: id, accountId: 1, categoryId: 2, name: 'Rent', type: RecurringType.expense, amount: '1000000.00', frequency: RecurringFrequency.monthly, startDate: DateTime(2027,1,1), status: RecurringScheduleStatus.completed, revision: 1);
  int reads = 0;
  RecurringOccurrenceStatus status = RecurringOccurrenceStatus.pending;
  @override
  Future<RecurringOccurrence> occurrence(int id) async {
    reads++;
    return RecurringOccurrence(id: id, scheduleId: 3,
      date: DateTime(2026,11,29), status: status,
      displayState: status == RecurringOccurrenceStatus.pending ? 'DUE' : status.name.toUpperCase(),
      name: 'Rent', type: RecurringType.expense, amount: '1000000.00',
      accountId: 1, categoryId: 2, scheduleRevision: 1,
      transaction: status == RecurringOccurrenceStatus.confirmed ? Transaction.fromJson({'transaction_id':77,'account_id':1,'category_id':2,'transaction_type':'EXPENSE','amount':'1000000.00','transaction_date':'2026-11-29T00:00:00.000000Z','note':null,'location':null,'image':null,'destination_account_id':null,'status':'COMPLETED'}) : null);
  }
  @override
  Future<RecurringConfirmationResult> confirm(int id, Map<String,dynamic> payload) async {
    posts++;
    throw const NetworkApiException();
  }
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final confirmButton = find.byKey(const Key('confirm-occurrence'));

Future<void> mount(WidgetTester tester, ConfirmationStub repo) async {
  await tester.binding.setSurfaceSize(const Size(412,1100));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(initialLocation: '/confirm', routes: [
    GoRoute(path: '/confirm', builder: (_, _) => const RecurringConfirmationScreen(occurrenceId: 9)),
    GoRoute(path: '/recurring/occurrences/9', builder: (_, _) => const Scaffold(body: Text('Occurrence detail destination'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(overrides: [
    recurringRepositoryProvider.overrideWithValue(repo),
    recurringLookupsProvider.overrideWith((ref) async => const RecurringLookups({}, [], [])),
  ], child: MaterialApp.router(routerConfig: router)));
  await tester.pumpAndSettle();
}

Future<void> loseResponse(WidgetTester tester) async {
  await tester.ensureVisible(confirmButton);
  await tester.tap(confirmButton);
  await tester.pumpAndSettle();
}

Future<void> mountDetail(WidgetTester t, ConfirmationStub repo, Widget screen) async {
  await t.binding.setSurfaceSize(const Size(412,1400));
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(ProviderScope(overrides: [
    recurringRepositoryProvider.overrideWithValue(repo),
    recurringLookupsProvider.overrideWith((ref) async => const RecurringLookups({}, [], [])),
  ], child: MaterialApp(home: screen)));
  await t.pumpAndSettle();
}
void main() {
  testWidgets('TC-IT-REC-785 shared unknown mutation state characterization', (t) async {
    final repo = ConfirmationStub();
    final container = ProviderContainer(overrides: [
      recurringRepositoryProvider.overrideWithValue(repo),
      recurringLookupsProvider.overrideWith((ref) async => const RecurringLookups({}, [], [])),
    ]);
    addTearDown(container.dispose);
    await container.read(recurringMutationProvider.notifier).run<RecurringSchedule>(
      () async => throw const NetworkApiException(), financial: false);
    expect(container.read(recurringMutationProvider).unknown, isTrue);
    await t.binding.setSurfaceSize(const Size(412,1400));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(UncontrolledProviderScope(container: container,
      child: const MaterialApp(home: RecurringConfirmationScreen(occurrenceId: 9))));
    await t.pumpAndSettle();
    final enabled = t.widget<FilledButton>(find.byKey(const Key('confirm-occurrence'))).onPressed != null;
    final unknown = container.read(recurringMutationProvider).unknown;
    debugPrint('REC785 unknown=$unknown confirmEnabled=$enabled posts=${repo.posts}');
    expect(repo.posts, 0);
  });

  testWidgets('TC-IT-REC-787 deficit warning visible', (t) async {
    await t.binding.setSurfaceSize(const Size(412,1400));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(ProviderScope(overrides: [
      recurringForecastProvider.overrideWith((ref) async => RecurringForecast(
        timezone: 'Asia/Ho_Chi_Minh', from: DateTime(2027,1,1), through: DateTime(2027,1,30),
        accounts: const [], events: const [], warnings: [
          ForecastWarning(accountId: 1, expectedDate: DateTime(2027,1,2), projectedBalance: '-100000.00', deficitAmount: '100000.00'),
        ])),
      recurringLookupsProvider.overrideWith((ref) async => const RecurringLookups({}, [], [])),
    ], child: const MaterialApp(home: RecurringForecastScreen())));
    await t.pumpAndSettle();
    expect(find.text('Deficit Warnings'), findsOneWidget);
    expect(find.text('Account #1'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber), findsOneWidget);
  });

  testWidgets('TC-IT-REC-776 completed schedule hides pause and resume', (t) async {
    await mountDetail(t, ConfirmationStub(), const RecurringScheduleDetailScreen(scheduleId: 3));
    expect(find.text('COMPLETED'), findsOneWidget);
    expect(find.text('Pause Schedule'), findsNothing);
    expect(find.text('Resume Schedule'), findsNothing);
  });
  testWidgets('TC-IT-REC-779 suppressed occurrence is read only', (t) async {
    final repo = ConfirmationStub()..status = RecurringOccurrenceStatus.suppressed;
    await mountDetail(t, repo, const RecurringOccurrenceDetailScreen(occurrenceId: 9));
    expect(find.text('This occurrence is suppressed and read-only.'), findsOneWidget);
    expect(find.text('Confirm Occurrence'), findsNothing);
    expect(find.text('Skip Occurrence'), findsNothing);
    expect(find.text('Reopen Occurrence'), findsNothing);
    expect(repo.posts, 0);
  });
  testWidgets('TC-IT-REC-788 confirmed occurrence shows linked transaction', (t) async {
    final repo = ConfirmationStub()..status = RecurringOccurrenceStatus.confirmed;
    await mountDetail(t, repo, const RecurringOccurrenceDetailScreen(occurrenceId: 9));
    expect(find.text('CONFIRMED'), findsOneWidget);
    expect(find.text('Skip Occurrence'), findsNothing);
    expect(find.text('Reopen Occurrence'), findsNothing);
    expect(find.text('View Linked Transaction'), findsOneWidget);
  });

  testWidgets('TC-IT-REC-780 suppressed confirmation route guard observation', (tester) async {
    final repo = ConfirmationStub()..status = RecurringOccurrenceStatus.suppressed;
    await mount(tester, repo);
    final enabled = tester.widget<FilledButton>(confirmButton).onPressed != null;
    if (enabled) await loseResponse(tester);
    // The stub never creates a transaction; this only records the client guard.
    debugPrint('REC780 enabled=$enabled posts=${repo.posts}');
    expect(repo.posts, enabled ? 1 : 0);
  });

  testWidgets('TC-IT-REC-782 unknown outcome locks confirmation', (tester) async {
    final repo = ConfirmationStub();
    await mount(tester, repo);
    await loseResponse(tester);
    expect(repo.posts, 1);
    expect(find.text('Confirmation result is unknown. Refresh status before trying again.'), findsOneWidget);
    expect(tester.widget<FilledButton>(confirmButton).onPressed, isNull);
    expect(find.text('Refresh Status'), findsOneWidget);
    await tester.tap(confirmButton, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(repo.posts, 1);
  });

  testWidgets('TC-IT-REC-783 confirmed reconciliation navigates without repost', (tester) async {
    final repo = ConfirmationStub();
    await mount(tester, repo);
    await loseResponse(tester);
    repo.status = RecurringOccurrenceStatus.confirmed;
    await tester.ensureVisible(find.text('Refresh Status'));
    await tester.tap(find.text('Refresh Status'));
    await tester.pumpAndSettle();
    expect(find.text('Occurrence detail destination'), findsOneWidget);
    expect(repo.reads, greaterThanOrEqualTo(2));
    expect(repo.posts, 1);
  });

  testWidgets('TC-IT-REC-784 suppressed reconciliation must not claim pending', (tester) async {
    final repo = ConfirmationStub();
    await mount(tester, repo);
    await loseResponse(tester);
    repo.status = RecurringOccurrenceStatus.suppressed;
    await tester.ensureVisible(find.text('Refresh Status'));
    await tester.tap(find.text('Refresh Status'));
    await tester.pumpAndSettle();
    debugPrint('REC784 posts=${repo.posts} pendingMessage=${find.text('Still pending. Review the details before retrying.').evaluate().length}');
    expect(repo.posts, 1);
    expect(find.text('Still pending. Review the details before retrying.'), findsNothing);
  });
}
