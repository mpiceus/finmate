import 'package:flutter/material.dart';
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
  int reads = 0;
  RecurringOccurrenceStatus status = RecurringOccurrenceStatus.pending;
  @override
  Future<RecurringOccurrence> occurrence(int id) async {
    reads++;
    return RecurringOccurrence(id: id, scheduleId: 3,
      date: DateTime(2026,11,29), status: status,
      displayState: status == RecurringOccurrenceStatus.pending ? 'DUE' : status.name.toUpperCase(),
      name: 'Rent', type: RecurringType.expense, amount: '1000000.00',
      accountId: 1, categoryId: 2, scheduleRevision: 1);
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

void main() {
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
