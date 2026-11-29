import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../accounts/presentation/providers/accounts_controller.dart';
import '../../../budgets/presentation/providers/budgets_controller.dart';
import '../../../transactions/presentation/providers/transactions_controller.dart';
import '../../../reports/presentation/providers/analytics_controller.dart';
import '../../../home/presentation/providers/home_controller.dart';
import '../../data/models/saving_goal.dart';
import '../../data/models/saving_goal_page.dart';
import '../../data/saving_goals_repository.dart';

enum SavingGoalsLoadStatus { initial, loading, success, empty, error }

class SavingGoalsState {
  const SavingGoalsState({
    this.filter = SavingGoalStatus.inProgress,
    this.status = SavingGoalsLoadStatus.initial,
    this.items = const [],
    this.pagination,
    this.error,
    this.isLoadingMore = false,
  });
  final SavingGoalStatus? filter;
  final SavingGoalsLoadStatus status;
  final List<SavingGoal> items;
  final SavingGoalPagination? pagination;
  final Object? error;
  final bool isLoadingMore;
  bool get canLoadMore => pagination?.hasMore == true && !isLoadingMore;
}

final savingGoalsControllerProvider =
    NotifierProvider<SavingGoalsController, SavingGoalsState>(
      SavingGoalsController.new,
    );

class SavingGoalsController extends Notifier<SavingGoalsState> {
  int _generation = 0;
  @override
  SavingGoalsState build() => const SavingGoalsState();
  Future<void> load() async {
    final generation = ++_generation;
    final filter = state.filter;
    state = SavingGoalsState(
      filter: filter,
      status: SavingGoalsLoadStatus.loading,
    );
    try {
      final page = await ref
          .read(savingGoalsRepositoryProvider)
          .getGoals(status: filter);
      if (generation != _generation) return;
      state = SavingGoalsState(
        filter: filter,
        status: page.items.isEmpty
            ? SavingGoalsLoadStatus.empty
            : SavingGoalsLoadStatus.success,
        items: page.items,
        pagination: page.pagination,
      );
    } catch (error) {
      if (generation == _generation) {
        state = SavingGoalsState(
          filter: filter,
          status: SavingGoalsLoadStatus.error,
          error: error,
        );
      }
    }
  }

  Future<void> changeFilter(SavingGoalStatus? filter) async {
    _generation++;
    state = SavingGoalsState(filter: filter);
    await load();
  }

  Future<void> loadMore() async {
    if (!state.canLoadMore) return;
    final generation = _generation;
    final old = state;
    state = SavingGoalsState(
      filter: old.filter,
      status: old.status,
      items: old.items,
      pagination: old.pagination,
      isLoadingMore: true,
    );
    try {
      final page = await ref
          .read(savingGoalsRepositoryProvider)
          .getGoals(status: old.filter, page: old.pagination!.currentPage + 1);
      if (generation != _generation) return;
      final unique = {for (final item in old.items) item.id: item};
      for (final item in page.items) {
        unique[item.id] = item;
      }
      state = SavingGoalsState(
        filter: old.filter,
        status: SavingGoalsLoadStatus.success,
        items: unique.values.toList(growable: false),
        pagination: page.pagination,
      );
    } catch (error) {
      if (generation == _generation) {
        state = SavingGoalsState(
          filter: old.filter,
          status: old.status,
          items: old.items,
          pagination: old.pagination,
          error: error,
        );
      }
    }
  }
}

final savingGoalDetailProvider = FutureProvider.autoDispose
    .family<SavingGoal, int>(
      (ref, id) => ref.watch(savingGoalsRepositoryProvider).getGoal(id),
      retry: (_, _) => null,
    );
final savingGoalSummaryProvider = FutureProvider.autoDispose
    .family<GoalProjection, int>(
      (ref, id) => ref.watch(savingGoalsRepositoryProvider).getSummary(id),
      retry: (_, _) => null,
    );
final goalContributionsProvider = FutureProvider.autoDispose
    .family<List<GoalContribution>, int>(
      (ref, id) =>
          ref.watch(savingGoalsRepositoryProvider).getContributions(id),
      retry: (_, _) => null,
    );
final goalReservationsProvider = FutureProvider<List<ReservationAccount>>(
  (ref) => ref.watch(savingGoalsRepositoryProvider).getReservations(),
  retry: (_, _) => null,
);

String serializeGoalDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

class SavingGoalDraft {
  const SavingGoalDraft({
    this.name = '',
    this.targetAmount = '',
    this.startDate,
    this.deadline,
    this.description = '',
  });
  factory SavingGoalDraft.fromGoal(SavingGoal value) => SavingGoalDraft(
    name: value.name,
    targetAmount: value.targetAmount,
    startDate: value.startDate,
    deadline: value.deadline,
    description: value.description ?? '',
  );
  final String name, targetAmount, description;
  final DateTime? startDate, deadline;
  SavingGoalDraft copyWith({
    String? name,
    String? targetAmount,
    DateTime? startDate,
    DateTime? deadline,
    String? description,
    bool clearDeadline = false,
  }) => SavingGoalDraft(
    name: name ?? this.name,
    targetAmount: targetAmount ?? this.targetAmount,
    startDate: startDate ?? this.startDate,
    deadline: clearDeadline ? null : deadline ?? this.deadline,
    description: description ?? this.description,
  );
  Map<String, dynamic> createPayload() => {
    'name': name.trim(),
    'target_amount': targetAmount.trim(),
    'start_date': serializeGoalDate(startDate!),
    if (deadline != null) 'deadline': serializeGoalDate(deadline!),
    if (description.trim().isNotEmpty) 'description': description.trim(),
  };
  Map<String, dynamic> changedPayload(SavingGoal original) {
    final current = createPayload();
    final old = SavingGoalDraft.fromGoal(original).createPayload();
    return {
      for (final entry in current.entries)
        if (old[entry.key] != entry.value) entry.key: entry.value,
      if (deadline == null && original.deadline != null) 'deadline': null,
      if (description.trim().isEmpty && original.description != null)
        'description': null,
    };
  }
}

class ContributionDraft {
  const ContributionDraft({
    this.accountId,
    this.amount = '',
    this.date,
    this.note = '',
  });
  final int? accountId;
  final String amount, note;
  final DateTime? date;
  ContributionDraft copyWith({
    int? accountId,
    String? amount,
    DateTime? date,
    String? note,
  }) => ContributionDraft(
    accountId: accountId ?? this.accountId,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    note: note ?? this.note,
  );
  Map<String, dynamic> payload() => {
    'account_id': accountId,
    'amount': amount.trim(),
    if (date != null) 'contribution_date': serializeGoalDate(date!),
    if (note.trim().isNotEmpty) 'note': note.trim(),
  };
}

class ReleaseDraft {
  const ReleaseDraft({this.amount = '', this.date, this.note = ''});
  final String amount, note;
  final DateTime? date;
  Map<String, dynamic> payload() => {
    'amount': amount.trim(),
    if (date != null) 'contribution_date': serializeGoalDate(date!),
    if (note.trim().isNotEmpty) 'note': note.trim(),
  };
}

class CompletionAllocation {
  const CompletionAllocation({
    this.accountId,
    this.categoryId,
    this.amount = '',
    this.date,
    this.note = '',
  });
  final int? accountId, categoryId;
  final String amount, note;
  final DateTime? date;
  CompletionAllocation copyWith({
    int? accountId,
    int? categoryId,
    String? amount,
    DateTime? date,
    String? note,
  }) => CompletionAllocation(
    accountId: accountId ?? this.accountId,
    categoryId: categoryId ?? this.categoryId,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    note: note ?? this.note,
  );
  Map<String, dynamic> payload() => {
    'account_id': accountId,
    'category_id': categoryId,
    'amount': amount.trim(),
    if (date != null) 'transaction_date': serializeGoalDate(date!),
    if (note.trim().isNotEmpty) 'note': note.trim(),
  };
}

class GoalMutationState {
  const GoalMutationState({
    this.goalDraft = const SavingGoalDraft(),
    this.contributionDraft = const ContributionDraft(),
    this.isSubmitting = false,
    this.error,
    this.validationErrors = const {},
    this.isOutcomeUnknown = false,
  });
  final SavingGoalDraft goalDraft;
  final ContributionDraft contributionDraft;
  final bool isSubmitting, isOutcomeUnknown;
  final Object? error;
  final Map<String, List<String>> validationErrors;
}

final goalMutationProvider =
    NotifierProvider<GoalMutationController, GoalMutationState>(
      GoalMutationController.new,
    );

class GoalMutationController extends Notifier<GoalMutationState> {
  @override
  GoalMutationState build() => const GoalMutationState();
  void setGoalDraft(SavingGoalDraft value) => state = GoalMutationState(
    goalDraft: value,
    contributionDraft: state.contributionDraft,
    validationErrors: state.validationErrors,
  );
  void setContributionDraft(ContributionDraft value) =>
      state = GoalMutationState(
        goalDraft: state.goalDraft,
        contributionDraft: value,
        validationErrors: state.validationErrors,
      );
  Future<SavingGoal?> create() => _goal(
    () => ref
        .read(savingGoalsRepositoryProvider)
        .createGoal(state.goalDraft.createPayload()),
  );
  Future<SavingGoal?> update(SavingGoal original) {
    final payload = state.goalDraft.changedPayload(original);
    if (payload.isEmpty) return Future.value(original);
    return _goal(
      () => ref
          .read(savingGoalsRepositoryProvider)
          .updateGoal(original.id, payload),
    );
  }

  Future<GoalMutationResult?> contribute(int id) => _ledger(
    () => ref
        .read(savingGoalsRepositoryProvider)
        .contribute(id, state.contributionDraft.payload()),
    id,
  );
  Future<GoalMutationResult?> release(
    int goalId,
    int contributionId,
    ReleaseDraft draft,
  ) => _ledger(
    () => ref
        .read(savingGoalsRepositoryProvider)
        .release(goalId, contributionId, draft.payload()),
    goalId,
  );
  Future<bool> cancel(int id) async {
    if (state.isSubmitting) return false;
    final old = state;
    state = GoalMutationState(
      goalDraft: old.goalDraft,
      contributionDraft: old.contributionDraft,
      isSubmitting: true,
    );
    try {
      await ref.read(savingGoalsRepositoryProvider).cancelGoal(id);
      _invalidateGoal(id, reservations: true, budgets: true);
      state = GoalMutationState(
        goalDraft: old.goalDraft,
        contributionDraft: old.contributionDraft,
      );
      return true;
    } catch (error) {
      _failure(error, old);
      return false;
    }
  }

  Future<GoalCompletionResult?> complete(
    int id,
    List<CompletionAllocation> values,
  ) => _completion(
    () => ref.read(savingGoalsRepositoryProvider).complete(id, {
      'expenses': values.map((e) => e.payload()).toList(growable: false),
    }),
    id,
  );
  Future<SavingGoal?> _goal(Future<SavingGoal> Function() action) async {
    if (state.isSubmitting) return null;
    final old = state;
    state = GoalMutationState(
      goalDraft: old.goalDraft,
      contributionDraft: old.contributionDraft,
      isSubmitting: true,
    );
    try {
      final result = await action();
      state = GoalMutationState(
        goalDraft: old.goalDraft,
        contributionDraft: old.contributionDraft,
      );
      _invalidateGoal(result.id, budgets: true);
      ref.read(reportRefreshSignalProvider.notifier).goal();
      return result;
    } catch (error) {
      _failure(error, old);
      return null;
    }
  }

  Future<GoalMutationResult?> _ledger(
    Future<GoalMutationResult> Function() action,
    int id,
  ) async {
    if (state.isSubmitting) return null;
    final old = state;
    state = GoalMutationState(
      goalDraft: old.goalDraft,
      contributionDraft: old.contributionDraft,
      isSubmitting: true,
    );
    try {
      final result = await action();
      state = GoalMutationState(
        goalDraft: old.goalDraft,
        contributionDraft: old.contributionDraft,
      );
      _invalidateGoal(
        id,
        reservations: true,
        contributions: true,
        budgets: true,
      );
      ref.read(reportRefreshSignalProvider.notifier).goal();
      return result;
    } catch (error) {
      _failure(error, old);
      return null;
    }
  }

  Future<GoalCompletionResult?> _completion(
    Future<GoalCompletionResult> Function() action,
    int id,
  ) async {
    if (state.isSubmitting) return null;
    final old = state;
    state = GoalMutationState(
      goalDraft: old.goalDraft,
      contributionDraft: old.contributionDraft,
      isSubmitting: true,
    );
    try {
      final result = await action();
      state = GoalMutationState(
        goalDraft: old.goalDraft,
        contributionDraft: old.contributionDraft,
      );
      _invalidateGoal(
        id,
        reservations: true,
        contributions: true,
        budgets: true,
      );
      ref.read(accountsControllerProvider.notifier).load();
      ref.read(transactionsControllerProvider.notifier).load();
      ref.invalidate(transactionLookupsProvider);
      ref.read(reportRefreshSignalProvider.notifier).goal(completion: true);
      return result;
    } catch (error) {
      _failure(error, old);
      return null;
    }
  }

  void _failure(Object error, GoalMutationState old) {
    state = GoalMutationState(
      goalDraft: old.goalDraft,
      contributionDraft: old.contributionDraft,
      error: error,
      validationErrors: error is ValidationApiException
          ? error.errors
          : const {},
      isOutcomeUnknown: error is NetworkApiException,
    );
  }

  void _invalidateGoal(
    int id, {
    bool reservations = false,
    bool contributions = false,
    bool budgets = false,
  }) {
    ref.read(homeRefreshSignalProvider.notifier).changed();
    ref.invalidate(savingGoalDetailProvider(id));
    ref.invalidate(savingGoalSummaryProvider(id));
    if (contributions) ref.invalidate(goalContributionsProvider(id));
    if (reservations) ref.invalidate(goalReservationsProvider);
    ref.read(savingGoalsControllerProvider.notifier).load();
    if (budgets) {
      for (final budget in ref.read(budgetsControllerProvider).items) {
        ref.invalidate(budgetDetailProvider(budget.id));
        ref.invalidate(budgetSummaryProvider(budget.id));
      }
      ref.read(budgetsControllerProvider.notifier).load();
    }
  }
}
