import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../accounts/presentation/providers/accounts_controller.dart';
import '../../../accounts/data/models/account.dart';
import '../../../categories/data/categories_repository.dart';
import '../../../categories/data/models/category.dart';
import '../../../budgets/presentation/providers/budgets_controller.dart';
import '../../../reports/presentation/providers/analytics_controller.dart';
import '../../../reports/data/reports_repository.dart';
import '../../../home/presentation/providers/home_controller.dart';
import '../../../transactions/presentation/providers/transactions_controller.dart';
import '../../data/models/recurring_models.dart';
import '../../data/recurring_repository.dart';

final recurringReportProvider = FutureProvider<RecurringReport>(
  (ref) => ref.watch(reportsRepositoryProvider).recurring(),
  retry: (_, _) => null,
);
final recurringForecastProvider = FutureProvider<RecurringForecast>(
  (ref) => ref.watch(recurringRepositoryProvider).forecast(),
  retry: (_, _) => null,
);
final recurringScheduleProvider = FutureProvider.autoDispose
    .family<RecurringSchedule, int>(
      (ref, id) => ref.watch(recurringRepositoryProvider).schedule(id),
      retry: (_, _) => null,
    );
final recurringOccurrenceProvider = FutureProvider.autoDispose
    .family<RecurringOccurrence, int>(
      (ref, id) => ref.watch(recurringRepositoryProvider).occurrence(id),
      retry: (_, _) => null,
    );

class RecurringLookups {
  const RecurringLookups(
    this.accounts,
    this.incomeCategories,
    this.expenseCategories,
  );
  final Map<int, Account> accounts;
  final List<Category> incomeCategories;
  final List<Category> expenseCategories;
  String accountName(int id) => accounts[id]?.name ?? 'Account #$id';
  String categoryName(int id) {
    Category? find(List<Category> nodes) {
      for (final item in nodes) {
        if (item.id == id) return item;
        final child = find(item.children);
        if (child != null) return child;
      }
      return null;
    }

    return find([...incomeCategories, ...expenseCategories])?.name ??
        'Category #$id';
  }
}

final recurringLookupsProvider = FutureProvider<RecurringLookups>((ref) async {
  final accounts = await ref.watch(accountLookupProvider.future);
  final repository = ref.watch(categoriesRepositoryProvider);
  final trees = await Future.wait([
    repository.getTree(type: CategoryType.income),
    repository.getTree(type: CategoryType.expense),
  ]);
  return RecurringLookups(accounts, trees[0], trees[1]);
});

class RecurringListState<T> {
  const RecurringListState({
    this.items = const [],
    this.loading = false,
    this.loadingMore = false,
    this.error,
    this.pagination,
    this.filter,
  });
  final List<T> items;
  final bool loading;
  final bool loadingMore;
  final Object? error;
  final RecurringPagination? pagination;
  final String? filter;
  bool get hasMore => pagination?.hasMore == true && !loadingMore;
}

final recurringSchedulesProvider =
    NotifierProvider<
      RecurringSchedulesController,
      RecurringListState<RecurringSchedule>
    >(RecurringSchedulesController.new);

class RecurringSchedulesController
    extends Notifier<RecurringListState<RecurringSchedule>> {
  int _generation = 0;
  @override
  RecurringListState<RecurringSchedule> build() => const RecurringListState();
  Future<void> load([String? status]) async {
    final generation = ++_generation;
    final filter = status == '' ? null : status ?? state.filter;
    state = RecurringListState(loading: true, filter: filter);
    try {
      final page = await ref
          .read(recurringRepositoryProvider)
          .schedules(status: filter);
      if (generation != _generation) return;
      state = RecurringListState(
        items: page.items,
        pagination: page.pagination,
        filter: filter,
      );
    } catch (e) {
      if (generation == _generation) {
        state = RecurringListState(error: e, filter: filter);
      }
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore) return;
    final snapshot = state;
    final generation = _generation;
    state = RecurringListState(
      items: snapshot.items,
      pagination: snapshot.pagination,
      filter: snapshot.filter,
      loadingMore: true,
    );
    try {
      final page = await ref
          .read(recurringRepositoryProvider)
          .schedules(
            page: snapshot.pagination!.currentPage + 1,
            status: snapshot.filter,
          );
      if (generation != _generation) return;
      final unique = {for (final item in snapshot.items) item.id: item};
      for (final item in page.items) {
        unique[item.id] = item;
      }
      state = RecurringListState(
        items: unique.values.toList(),
        pagination: page.pagination,
        filter: snapshot.filter,
      );
    } catch (e) {
      if (generation == _generation) {
        state = RecurringListState(
          items: snapshot.items,
          pagination: snapshot.pagination,
          filter: snapshot.filter,
          error: e,
        );
      }
    }
  }
}

final recurringOccurrencesProvider =
    NotifierProvider<
      RecurringOccurrencesController,
      RecurringListState<RecurringOccurrence>
    >(RecurringOccurrencesController.new);

class RecurringOccurrencesController
    extends Notifier<RecurringListState<RecurringOccurrence>> {
  int _generation = 0;
  @override
  RecurringListState<RecurringOccurrence> build() => const RecurringListState();
  Future<void> load([String? stateFilter]) async {
    final generation = ++_generation;
    final filter = stateFilter == '' ? null : stateFilter ?? state.filter;
    state = RecurringListState(loading: true, filter: filter);
    try {
      final page = await ref
          .read(recurringRepositoryProvider)
          .occurrences(state: filter);
      if (generation != _generation) return;
      state = RecurringListState(
        items: page.items,
        pagination: page.pagination,
        filter: filter,
      );
    } catch (e) {
      if (generation == _generation) {
        state = RecurringListState(error: e, filter: filter);
      }
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore) return;
    final snapshot = state;
    final generation = _generation;
    state = RecurringListState(
      items: snapshot.items,
      pagination: snapshot.pagination,
      filter: snapshot.filter,
      loadingMore: true,
    );
    try {
      final page = await ref
          .read(recurringRepositoryProvider)
          .occurrences(
            page: snapshot.pagination!.currentPage + 1,
            state: snapshot.filter,
          );
      if (generation != _generation) return;
      final unique = {for (final item in snapshot.items) item.id: item};
      for (final item in page.items) {
        unique[item.id] = item;
      }
      state = RecurringListState(
        items: unique.values.toList(),
        pagination: page.pagination,
        filter: snapshot.filter,
      );
    } catch (e) {
      if (generation == _generation) {
        state = RecurringListState(
          items: snapshot.items,
          pagination: snapshot.pagination,
          filter: snapshot.filter,
          error: e,
        );
      }
    }
  }
}

class RecurringMutationState {
  const RecurringMutationState({
    this.submitting = false,
    this.error,
    this.unknown = false,
  });
  final bool submitting;
  final Object? error;
  final bool unknown;
}

final recurringMutationProvider =
    NotifierProvider<RecurringMutationController, RecurringMutationState>(
      RecurringMutationController.new,
    );

class RecurringMutationController extends Notifier<RecurringMutationState> {
  @override
  RecurringMutationState build() => const RecurringMutationState();
  Future<T?> run<T>(
    Future<T> Function() action, {
    required bool financial,
    int? scheduleId,
    int? occurrenceId,
  }) async {
    if (state.submitting) return null;
    state = const RecurringMutationState(submitting: true);
    try {
      final result = await action();
      state = const RecurringMutationState();
      _refresh(
        scheduleId: scheduleId,
        occurrenceId: occurrenceId,
        financial: financial,
      );
      return result;
    } on NetworkApiException catch (e) {
      state = RecurringMutationState(error: e, unknown: true);
    } catch (e) {
      state = RecurringMutationState(error: e);
    }
    return null;
  }

  void reset() => state = const RecurringMutationState();
  void _refresh({int? scheduleId, int? occurrenceId, required bool financial}) {
    ref.read(homeRefreshSignalProvider.notifier).changed();
    ref.read(recurringSchedulesProvider.notifier).load();
    ref.read(recurringOccurrencesProvider.notifier).load();
    ref.invalidate(recurringReportProvider);
    ref.invalidate(recurringForecastProvider);
    if (scheduleId != null) {
      ref.invalidate(recurringScheduleProvider(scheduleId));
    }
    if (occurrenceId != null) {
      ref.invalidate(recurringOccurrenceProvider(occurrenceId));
    }
    if (financial) {
      ref.read(transactionsControllerProvider.notifier).load();
      ref.read(accountsControllerProvider.notifier).refreshAfterMutation();
      ref.read(budgetsControllerProvider.notifier).load();
      ref.read(reportRefreshSignalProvider.notifier).transaction(expense: true);
    }
  }
}
