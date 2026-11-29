import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../budgets/data/budgets_repository.dart';
import '../../../budgets/data/models/budget.dart';
import '../../../recurring/data/recurring_repository.dart';
import '../../../reports/data/models/report_models.dart';
import '../../../reports/data/reports_repository.dart';
import '../../../transactions/data/models/transaction.dart';
import '../../../transactions/data/models/transaction_filter.dart';
import '../../../transactions/data/transactions_repository.dart';

class HomeState {
  HomeState({
    this.overview = const AsyncLoading(),
    this.cashFlow = const AsyncLoading(),
    this.budget = const AsyncLoading(),
    this.goals = const AsyncLoading(),
    this.transactions = const AsyncLoading(),
    this.upcoming = const AsyncLoading(),
    this.refreshing = false,
  });
  final AsyncValue<OverviewReport> overview;
  final AsyncValue<CashFlowReport> cashFlow;
  final AsyncValue<Budget?> budget;
  final AsyncValue<SavingGoalsReport> goals;
  final AsyncValue<List<Transaction>> transactions;
  final AsyncValue<List<HomeUpcomingItem>> upcoming;
  final bool refreshing;

  HomeState copyWith({
    AsyncValue<OverviewReport>? overview,
    AsyncValue<CashFlowReport>? cashFlow,
    AsyncValue<Budget?>? budget,
    AsyncValue<SavingGoalsReport>? goals,
    AsyncValue<List<Transaction>>? transactions,
    AsyncValue<List<HomeUpcomingItem>>? upcoming,
    bool? refreshing,
  }) => HomeState(
    overview: overview ?? this.overview,
    cashFlow: cashFlow ?? this.cashFlow,
    budget: budget ?? this.budget,
    goals: goals ?? this.goals,
    transactions: transactions ?? this.transactions,
    upcoming: upcoming ?? this.upcoming,
    refreshing: refreshing ?? this.refreshing,
  );
}

class HomeUpcomingItem {
  const HomeUpcomingItem({
    required this.name,
    required this.date,
    required this.amount,
    required this.label,
    this.occurrenceId,
  });
  final String name, amount, label;
  final DateTime date;
  final int? occurrenceId;
}

final homeControllerProvider = NotifierProvider<HomeController, HomeState>(
  HomeController.new,
);

final homeRefreshSignalProvider = NotifierProvider<HomeRefreshSignal, int>(
  HomeRefreshSignal.new,
);

class HomeRefreshSignal extends Notifier<int> {
  @override
  int build() => 0;
  void changed() => state++;
}

class HomeController extends Notifier<HomeState> {
  int _generation = 0;
  @override
  HomeState build() => HomeState();

  Future<void> load({bool refresh = false}) async {
    final generation = ++_generation;
    if (refresh) {
      state = state.copyWith(refreshing: true);
    } else {
      state = HomeState();
    }
    final now = DateTime.now();
    final period = ReportPeriod(ReportPeriodKind.monthly, now);
    final reports = ref.read(reportsRepositoryProvider);

    Future<void> section<T>(
      Future<T> request,
      HomeState Function(AsyncValue<T>) update,
    ) async {
      try {
        final value = await request;
        if (generation == _generation) state = update(AsyncData(value));
      } catch (error, stack) {
        if (generation == _generation) {
          state = update(AsyncError(error, stack));
        }
      }
    }

    await Future.wait([
      section(reports.overview(period), (v) => state.copyWith(overview: v)),
      section(reports.cashFlow(period), (v) => state.copyWith(cashFlow: v)),
      section(_currentBudget(now), (v) => state.copyWith(budget: v)),
      section(reports.savingGoals(period), (v) => state.copyWith(goals: v)),
      section(_recentTransactions(), (v) => state.copyWith(transactions: v)),
      section(_upcoming(), (v) => state.copyWith(upcoming: v)),
    ]);
    if (generation == _generation) state = state.copyWith(refreshing: false);
  }

  Future<Budget?> _currentBudget(DateTime now) async {
    final page = await ref
        .read(budgetsRepositoryProvider)
        .getBudgets(status: BudgetStatus.active, perPage: 100);
    final day = DateTime(now.year, now.month, now.day);
    for (final value in page.items) {
      if (!day.isBefore(value.startDate) && !day.isAfter(value.endDate)) {
        return value;
      }
    }
    return null;
  }

  Future<List<Transaction>> _recentTransactions() async {
    final page = await ref
        .read(transactionsRepositoryProvider)
        .getTransactions(
          const TransactionFilter(status: TransactionStatus.completed),
          1,
        );
    return page.items
        .where((item) => !item.isFuture)
        .take(5)
        .toList(growable: false);
  }

  Future<List<HomeUpcomingItem>> _upcoming() async {
    final page = await ref.read(recurringRepositoryProvider).occurrences();
    const visible = {'UPCOMING', 'DUE', 'OVERDUE'};
    final persisted = page.items
        .where((item) => visible.contains(item.displayState))
        .take(3)
        .map(
          (item) => HomeUpcomingItem(
            name: item.name,
            date: item.date,
            amount: item.amount,
            label: '${item.displayState} • MATERIALIZED',
            occurrenceId: item.id,
          ),
        )
        .toList(growable: false);
    if (persisted.isNotEmpty) return persisted;

    final forecast = await ref.read(recurringRepositoryProvider).forecast();
    return forecast.events
        .where((event) => event.kind == 'PROJECTED')
        .take(3)
        .map(
          (event) => HomeUpcomingItem(
            name: event.name ?? 'Recurring forecast',
            date: event.date,
            amount: event.amount,
            label: event.isVirtual
                ? 'VIRTUAL FORECAST'
                : 'MATERIALIZED FORECAST',
            occurrenceId: event.occurrenceId,
          ),
        )
        .toList(growable: false);
  }
}
