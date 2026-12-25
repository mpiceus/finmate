import 'package:finmate_app/features/transactions/presentation/providers/transactions_controller.dart';
import 'package:finmate_app/features/accounts/presentation/providers/accounts_controller.dart';
import 'package:finmate_app/features/budgets/presentation/providers/budgets_controller.dart';
import 'package:finmate_app/features/home/presentation/providers/home_controller.dart';
import 'package:finmate_app/features/reports/presentation/providers/analytics_controller.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finmate_app/core/network/api_exception.dart';
import 'package:finmate_app/features/recurring/data/models/recurring_models.dart';
import 'package:finmate_app/features/recurring/data/recurring_repository.dart';
import 'package:finmate_app/features/recurring/presentation/providers/recurring_controller.dart';

class StubRepo implements RecurringRepository {
  late Future<RecurringPage<RecurringSchedule>> Function(int, String?) read;
  @override
  Future<RecurringPage<RecurringSchedule>> schedules({int page = 1, String? status}) => read(page, status);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

RecurringSchedule schedule(int id) => RecurringSchedule(
  id: id, accountId: 1, categoryId: 2, name: 'Rent',
  type: RecurringType.expense, amount: '1000000.00',
  frequency: RecurringFrequency.monthly, startDate: DateTime(2027,1,1),
  status: RecurringScheduleStatus.active, revision: 1,
);
RecurringPage<RecurringSchedule> page(List<int> ids, int n) =>
  RecurringPage(ids.map(schedule).toList(), RecurringPagination(n, 15, 16, 2));

class TxRefreshSpy extends TransactionsController {
  int calls = 0;
  @override
  Future<void> load() async { calls++; }
}
class AccRefreshSpy extends AccountsController {
  int calls = 0;
  @override
  Future<void> refreshAfterMutation() async { calls++; }
}
class BudRefreshSpy extends BudgetsController {
  int calls = 0;
  @override
  Future<void> load() async { calls++; }
}
class ReportRefreshSpy extends ReportRefreshNotifier {
  int calls = 0;
  @override
  void transaction({required bool expense}) {
    calls++;
    super.transaction(expense: expense);
  }
}
class RefreshRepo extends StubRepo {
  int schedulesRead = 0, occurrencesRead = 0;
  @override
  Future<RecurringPage<RecurringSchedule>> schedules({int page = 1, String? status}) async {
    schedulesRead++;
    return RecurringPage([scheduleFixture()], RecurringPagination(1,15,1,1));
  }
  RecurringSchedule scheduleFixture() => RecurringSchedule(id: 3, accountId: 1, categoryId: 2, name: 'Rent', type: RecurringType.expense, amount: '1000000.00', frequency: RecurringFrequency.monthly, startDate: DateTime(2027,1,1), status: RecurringScheduleStatus.active, revision: 1);
  @override
  Future<RecurringPage<RecurringOccurrence>> occurrences({int page = 1, String? state, int? scheduleId}) async {
    occurrencesRead++;
    return RecurringPage([], RecurringPagination(1,15,0,1));
  }
}
void main() {
  test('TC-IT-REC-786 successful financial mutation refresh dispatch (partial FE)', () async {
    final repo = RefreshRepo();
    final tx = TxRefreshSpy(), acc = AccRefreshSpy(), bud = BudRefreshSpy(), rpt = ReportRefreshSpy();
    final c = ProviderContainer(overrides: [
      recurringRepositoryProvider.overrideWithValue(repo),
      transactionsControllerProvider.overrideWith(() => tx),
      accountsControllerProvider.overrideWith(() => acc),
      budgetsControllerProvider.overrideWith(() => bud),
      reportRefreshSignalProvider.overrideWith(() => rpt),
    ]);
    addTearDown(c.dispose);
    final homeBefore = c.read(homeRefreshSignalProvider);
    final result = await c.read(recurringMutationProvider.notifier).run<int>(() async => 77,
      financial: true, scheduleId: 3, occurrenceId: 9);
    await c.pump();
    expect(result, 77);
    expect(c.read(recurringMutationProvider).error, isNull);
    expect(c.read(homeRefreshSignalProvider), homeBefore + 1);
    expect(repo.schedulesRead, 1);
    expect(repo.occurrencesRead, 1);
    expect(tx.calls, 1);
    expect(acc.calls, 1);
    expect(bud.calls, 1);
    expect(rpt.calls, 1);
  });

  late StubRepo repo;
  late ProviderContainer container;
  setUp(() {
    repo = StubRepo();
    container = ProviderContainer(overrides: [
      recurringRepositoryProvider.overrideWithValue(repo),
    ]);
  });
  tearDown(() => container.dispose());

  test('TC-UT-REC-044 stale filter response cannot overwrite latest', () async {
    final a = Completer<RecurringPage<RecurringSchedule>>();
    final b = Completer<RecurringPage<RecurringSchedule>>();
    repo.read = (_, filter) => filter == 'ACTIVE' ? a.future : b.future;
    final controller = container.read(recurringSchedulesProvider.notifier);
    final first = controller.load('ACTIVE');
    final second = controller.load('PAUSED');
    b.complete(page([4], 1));
    await second;
    a.complete(page([3], 1));
    await first;
    final state = container.read(recurringSchedulesProvider);
    expect(state.filter, 'PAUSED');
    expect(state.items.map((e) => e.id), [4]);
    expect(state.loading, isFalse);
  });

  test('TC-UT-REC-045 overlapping pages deduplicate IDs', () async {
    final calls = <int>[];
    repo.read = (n, _) async {
      calls.add(n);
      return n == 1 ? page([3,4],1) : page([4,5],2);
    };
    final controller = container.read(recurringSchedulesProvider.notifier);
    await controller.load();
    await controller.loadMore();
    final state = container.read(recurringSchedulesProvider);
    expect(calls, [1,2]);
    expect(state.items.map((e) => e.id), [3,4,5]);
    expect(state.hasMore, isFalse);
    expect(state.loadingMore, isFalse);
  });

  test('TC-UT-REC-046 second mutation cannot execute while first pending', () async {
    final gate = Completer<int>();
    var calls = 0;
    final controller = container.read(recurringMutationProvider.notifier);
    final first = controller.run<int>(() { calls++; return gate.future; }, financial: false);
    expect(container.read(recurringMutationProvider).submitting, isTrue);
    final second = await controller.run<int>(() async { calls++; return 2; }, financial: false);
    expect(second, isNull);
    expect(calls, 1);
    // Fail the first action deliberately to isolate concurrency from refresh dependencies.
    gate.completeError(const NetworkApiException());
    expect(await first, isNull);
    expect(container.read(recurringMutationProvider).submitting, isFalse);
    expect(calls, 1);
  });

  test('TC-UT-REC-047 network error marks outcome unknown', () async {
    final controller = container.read(recurringMutationProvider.notifier);
    final result = await controller.run<int>(() async => throw const NetworkApiException(), financial: true);
    final state = container.read(recurringMutationProvider);
    expect(result, isNull);
    expect(state.submitting, isFalse);
    expect(state.unknown, isTrue);
    expect(state.error, isA<NetworkApiException>());
  });
}
