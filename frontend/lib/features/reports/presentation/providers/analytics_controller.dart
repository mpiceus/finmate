import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/report_models.dart';
import '../../data/reports_repository.dart';

class AnalyticsState {
  AnalyticsState({
    ReportPeriod? period,
    this.overview = const AsyncLoading(),
    this.cashFlow = const AsyncLoading(),
    this.categories = const AsyncLoading(),
    this.goals = const AsyncLoading(),
    this.isRefreshing = false,
  }) : period =
           period ?? ReportPeriod(ReportPeriodKind.monthly, DateTime.now());
  final ReportPeriod period;
  final AsyncValue<OverviewReport> overview;
  final AsyncValue<CashFlowReport> cashFlow;
  final AsyncValue<CategoryReport> categories;
  final AsyncValue<SavingGoalsReport> goals;
  final bool isRefreshing;
  AnalyticsState copyWith({
    ReportPeriod? period,
    AsyncValue<OverviewReport>? overview,
    AsyncValue<CashFlowReport>? cashFlow,
    AsyncValue<CategoryReport>? categories,
    AsyncValue<SavingGoalsReport>? goals,
    bool? isRefreshing,
  }) => AnalyticsState(
    period: period ?? this.period,
    overview: overview ?? this.overview,
    cashFlow: cashFlow ?? this.cashFlow,
    categories: categories ?? this.categories,
    goals: goals ?? this.goals,
    isRefreshing: isRefreshing ?? this.isRefreshing,
  );
}

final analyticsControllerProvider =
    NotifierProvider<AnalyticsController, AnalyticsState>(
      AnalyticsController.new,
    );

class ReportRefreshSignal {
  const ReportRefreshSignal({
    this.overview = 0,
    this.cashFlow = 0,
    this.categories = 0,
    this.goals = 0,
  });
  final int overview, cashFlow, categories, goals;
}

final reportRefreshSignalProvider =
    NotifierProvider<ReportRefreshNotifier, ReportRefreshSignal>(
      ReportRefreshNotifier.new,
    );

class ReportRefreshNotifier extends Notifier<ReportRefreshSignal> {
  @override
  ReportRefreshSignal build() => const ReportRefreshSignal();
  void transaction({required bool expense}) => state = ReportRefreshSignal(
    overview: state.overview + 1,
    cashFlow: state.cashFlow + 1,
    categories: state.categories + (expense ? 1 : 0),
    goals: state.goals,
  );
  void goal({bool completion = false}) => state = ReportRefreshSignal(
    overview: state.overview + (completion ? 1 : 0),
    cashFlow: state.cashFlow + (completion ? 1 : 0),
    categories: state.categories + (completion ? 1 : 0),
    goals: state.goals + 1,
  );
}

class AnalyticsController extends Notifier<AnalyticsState> {
  int _generation = 0;
  @override
  AnalyticsState build() => AnalyticsState();

  Future<void> load({bool refresh = false}) async {
    final generation = ++_generation;
    final period = state.period;
    if (refresh) {
      state = state.copyWith(isRefreshing: true);
    } else {
      state = state.copyWith(
        overview: const AsyncLoading(),
        cashFlow: const AsyncLoading(),
        categories: const AsyncLoading(),
        goals: const AsyncLoading(),
      );
    }
    final repository = ref.read(reportsRepositoryProvider);
    Future<void> overview() async {
      try {
        final value = await repository.overview(period);
        if (generation == _generation) {
          state = state.copyWith(overview: AsyncData(value));
        }
      } catch (e, st) {
        if (generation == _generation) {
          state = state.copyWith(overview: AsyncError(e, st));
        }
      }
    }

    Future<void> cashFlow() async {
      try {
        final value = await repository.cashFlow(period);
        if (generation == _generation) {
          state = state.copyWith(cashFlow: AsyncData(value));
        }
      } catch (e, st) {
        if (generation == _generation) {
          state = state.copyWith(cashFlow: AsyncError(e, st));
        }
      }
    }

    Future<void> categories() async {
      try {
        final value = await repository.categories(period);
        if (generation == _generation) {
          state = state.copyWith(categories: AsyncData(value));
        }
      } catch (e, st) {
        if (generation == _generation) {
          state = state.copyWith(categories: AsyncError(e, st));
        }
      }
    }

    Future<void> goals() async {
      try {
        final value = await repository.savingGoals(period);
        if (generation == _generation) {
          state = state.copyWith(goals: AsyncData(value));
        }
      } catch (e, st) {
        if (generation == _generation) {
          state = state.copyWith(goals: AsyncError(e, st));
        }
      }
    }

    await Future.wait([overview(), cashFlow(), categories(), goals()]);
    if (generation == _generation) {
      state = state.copyWith(isRefreshing: false);
    }
  }

  Future<void> changeKind(ReportPeriodKind kind) async {
    state = AnalyticsState(period: state.period.changeKind(kind));
    await load();
  }

  Future<void> move(int delta) async {
    state = AnalyticsState(period: state.period.move(delta));
    await load();
  }

  Future<void> refreshSections(
    ReportRefreshSignal old,
    ReportRefreshSignal next,
  ) async {
    final generation = _generation;
    final period = state.period;
    final repository = ref.read(reportsRepositoryProvider);
    final tasks = <Future<void>>[];
    if (old.overview != next.overview) {
      tasks.add(
        repository
            .overview(period)
            .then((value) {
              if (generation == _generation) {
                state = state.copyWith(overview: AsyncData(value));
              }
            })
            .catchError((Object e, StackTrace st) {
              if (generation == _generation) {
                state = state.copyWith(overview: AsyncError(e, st));
              }
            }),
      );
    }
    if (old.cashFlow != next.cashFlow) {
      tasks.add(
        repository
            .cashFlow(period)
            .then((value) {
              if (generation == _generation) {
                state = state.copyWith(cashFlow: AsyncData(value));
              }
            })
            .catchError((Object e, StackTrace st) {
              if (generation == _generation) {
                state = state.copyWith(cashFlow: AsyncError(e, st));
              }
            }),
      );
    }
    if (old.categories != next.categories) {
      tasks.add(
        repository
            .categories(period)
            .then((value) {
              if (generation == _generation) {
                state = state.copyWith(categories: AsyncData(value));
              }
            })
            .catchError((Object e, StackTrace st) {
              if (generation == _generation) {
                state = state.copyWith(categories: AsyncError(e, st));
              }
            }),
      );
    }
    if (old.goals != next.goals) {
      tasks.add(
        repository
            .savingGoals(period)
            .then((value) {
              if (generation == _generation) {
                state = state.copyWith(goals: AsyncData(value));
              }
            })
            .catchError((Object e, StackTrace st) {
              if (generation == _generation) {
                state = state.copyWith(goals: AsyncError(e, st));
              }
            }),
      );
    }
    await Future.wait(tasks);
  }
}
