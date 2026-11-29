import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../home/presentation/providers/home_controller.dart';
import '../../data/budgets_repository.dart';
import '../../data/models/budget.dart';
import '../../data/models/budget_page.dart';

enum BudgetsLoadStatus { initial, loading, success, empty, error }

class BudgetsState {
  const BudgetsState({
    this.filter = BudgetStatus.active,
    this.status = BudgetsLoadStatus.initial,
    this.items = const [],
    this.pagination,
    this.error,
    this.isLoadingMore = false,
  });
  final BudgetStatus? filter;
  final BudgetsLoadStatus status;
  final List<Budget> items;
  final BudgetPagination? pagination;
  final Object? error;
  final bool isLoadingMore;
  bool get canLoadMore => pagination?.hasMore == true && !isLoadingMore;
}

final budgetsControllerProvider =
    NotifierProvider<BudgetsController, BudgetsState>(BudgetsController.new);

class BudgetsController extends Notifier<BudgetsState> {
  int _generation = 0;
  @override
  BudgetsState build() => const BudgetsState();
  Future<void> load() async {
    final generation = ++_generation;
    final filter = state.filter;
    state = BudgetsState(filter: filter, status: BudgetsLoadStatus.loading);
    try {
      final page = await ref
          .read(budgetsRepositoryProvider)
          .getBudgets(status: filter);
      if (generation != _generation) return;
      state = BudgetsState(
        filter: filter,
        status: page.items.isEmpty
            ? BudgetsLoadStatus.empty
            : BudgetsLoadStatus.success,
        items: page.items,
        pagination: page.pagination,
      );
    } catch (error) {
      if (generation != _generation) return;
      state = BudgetsState(
        filter: filter,
        status: BudgetsLoadStatus.error,
        error: error,
      );
    }
  }

  Future<void> changeFilter(BudgetStatus? filter) async {
    _generation++;
    state = BudgetsState(filter: filter);
    await load();
  }

  Future<void> loadMore() async {
    if (!state.canLoadMore) return;
    final generation = _generation;
    final snapshot = state;
    state = BudgetsState(
      filter: snapshot.filter,
      status: snapshot.status,
      items: snapshot.items,
      pagination: snapshot.pagination,
      isLoadingMore: true,
    );
    try {
      final page = await ref
          .read(budgetsRepositoryProvider)
          .getBudgets(
            status: snapshot.filter,
            page: snapshot.pagination!.currentPage + 1,
          );
      if (generation != _generation) return;
      final unique = {for (final item in snapshot.items) item.id: item};
      for (final item in page.items) {
        unique[item.id] = item;
      }
      state = BudgetsState(
        filter: snapshot.filter,
        status: BudgetsLoadStatus.success,
        items: unique.values.toList(growable: false),
        pagination: page.pagination,
      );
    } catch (error) {
      if (generation != _generation) return;
      state = BudgetsState(
        filter: snapshot.filter,
        status: snapshot.status,
        items: snapshot.items,
        pagination: snapshot.pagination,
        error: error,
      );
    }
  }
}

final budgetDetailProvider = FutureProvider.autoDispose.family<Budget, int>(
  (ref, id) => ref.watch(budgetsRepositoryProvider).getBudget(id),
  retry: (_, _) => null,
);
final budgetSummaryProvider = FutureProvider.autoDispose
    .family<BudgetSummary, int>(
      (ref, id) => ref.watch(budgetsRepositoryProvider).getSummary(id),
      retry: (_, _) => null,
    );

class BudgetDraft {
  const BudgetDraft({
    this.name = '',
    this.limitAmount = '',
    this.startDate,
    this.endDate,
    this.alertThreshold = '',
  });
  factory BudgetDraft.fromBudget(Budget budget) => BudgetDraft(
    name: budget.name,
    limitAmount: budget.limitAmount,
    startDate: budget.startDate,
    endDate: budget.endDate,
    alertThreshold: budget.alertThreshold,
  );
  final String name;
  final String limitAmount;
  final DateTime? startDate;
  final DateTime? endDate;
  final String alertThreshold;
  BudgetDraft copyWith({
    String? name,
    String? limitAmount,
    DateTime? startDate,
    DateTime? endDate,
    String? alertThreshold,
  }) => BudgetDraft(
    name: name ?? this.name,
    limitAmount: limitAmount ?? this.limitAmount,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    alertThreshold: alertThreshold ?? this.alertThreshold,
  );
  Map<String, dynamic> createPayload() => {
    'name': name.trim(),
    'limit_amount': limitAmount.trim(),
    'start_date': serializeBudgetDate(startDate!),
    'end_date': serializeBudgetDate(endDate!),
    if (alertThreshold.trim().isNotEmpty)
      'alert_threshold': alertThreshold.trim(),
  };
  Map<String, dynamic> changedPayload(Budget original) {
    final current = createPayload();
    final previous = BudgetDraft.fromBudget(original).createPayload();
    return {
      for (final entry in current.entries)
        if (previous[entry.key] != entry.value) entry.key: entry.value,
    };
  }
}

String serializeBudgetDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

class BudgetMutationState {
  const BudgetMutationState({
    this.draft = const BudgetDraft(),
    this.isSubmitting = false,
    this.error,
    this.validationErrors = const {},
    this.isOutcomeUnknown = false,
  });
  final BudgetDraft draft;
  final bool isSubmitting;
  final Object? error;
  final Map<String, List<String>> validationErrors;
  final bool isOutcomeUnknown;
}

final budgetMutationProvider =
    NotifierProvider<BudgetMutationController, BudgetMutationState>(
      BudgetMutationController.new,
    );

class BudgetMutationController extends Notifier<BudgetMutationState> {
  @override
  BudgetMutationState build() => const BudgetMutationState();
  void setDraft(BudgetDraft draft) => state = BudgetMutationState(
    draft: draft,
    validationErrors: state.validationErrors,
  );
  Future<Budget?> create() => _mutate(
    () => ref
        .read(budgetsRepositoryProvider)
        .createBudget(state.draft.createPayload()),
  );
  Future<Budget?> update(Budget original) {
    final payload = state.draft.changedPayload(original);
    if (payload.isEmpty) return Future.value(original);
    return _mutate(
      () => ref
          .read(budgetsRepositoryProvider)
          .updateBudget(original.id, payload),
    );
  }

  Future<bool> deactivate(Budget budget) async {
    if (state.isSubmitting) return false;
    final draft = state.draft;
    state = BudgetMutationState(draft: draft, isSubmitting: true);
    try {
      await ref.read(budgetsRepositoryProvider).deactivateBudget(budget.id);
      _invalidate(budget.id);
      state = BudgetMutationState(draft: draft);
      return true;
    } on NetworkApiException catch (error) {
      state = BudgetMutationState(
        draft: draft,
        error: error,
        isOutcomeUnknown: true,
      );
    } catch (error) {
      state = BudgetMutationState(draft: draft, error: error);
    }
    return false;
  }

  Future<Budget?> reactivate(Budget budget) => _mutate(
    () => ref.read(budgetsRepositoryProvider).updateBudget(budget.id, {
      'status': BudgetStatus.active.wireValue,
    }),
  );
  Future<Budget?> _mutate(Future<Budget> Function() action) async {
    if (state.isSubmitting) return null;
    final draft = state.draft;
    state = BudgetMutationState(draft: draft, isSubmitting: true);
    try {
      final result = await action();
      state = BudgetMutationState(draft: draft);
      _invalidate(result.id);
      return result;
    } on ValidationApiException catch (error) {
      state = BudgetMutationState(
        draft: draft,
        error: error,
        validationErrors: error.errors,
      );
    } on NetworkApiException catch (error) {
      state = BudgetMutationState(
        draft: draft,
        error: error,
        isOutcomeUnknown: true,
      );
    } catch (error) {
      state = BudgetMutationState(draft: draft, error: error);
    }
    return null;
  }

  void _invalidate(int id) {
    ref.invalidate(budgetDetailProvider(id));
    ref.invalidate(budgetSummaryProvider(id));
    ref.read(budgetsControllerProvider.notifier).load();
    ref.read(homeRefreshSignalProvider.notifier).changed();
  }
}
