import 'dart:async';

import 'package:dio/dio.dart';
import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/core/theme/finmate_theme.dart';
import 'package:finmate_app/features/reports/data/models/report_models.dart';
import 'package:finmate_app/features/reports/data/reports_repository.dart';
import 'package:finmate_app/features/reports/presentation/providers/analytics_controller.dart';
import 'package:finmate_app/features/reports/presentation/screens/analytics_screen.dart';
import 'package:finmate_app/features/reports/presentation/widgets/analytics_widgets.dart';
import 'package:finmate_app/features/recurring/data/models/recurring_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Report periods', () {
    test('daily, Monday weekly, monthly and yearly boundaries are exact', () {
      final anchor = DateTime(2026, 11, 17); // Tuesday.
      expect(ReportPeriod(ReportPeriodKind.daily, anchor).query, {
        'date_from': '2026-11-17',
        'date_to': '2026-11-17',
        'group_by': 'day',
      });
      expect(ReportPeriod(ReportPeriodKind.weekly, anchor).query, {
        'date_from': '2026-11-16',
        'date_to': '2026-11-22',
        'group_by': 'day',
      });
      expect(ReportPeriod(ReportPeriodKind.monthly, anchor).query, {
        'date_from': '2026-11-01',
        'date_to': '2026-11-30',
        'group_by': 'day',
      });
      expect(ReportPeriod(ReportPeriodKind.yearly, anchor).query, {
        'date_from': '2026-01-01',
        'date_to': '2026-12-31',
        'group_by': 'month',
      });
      expect(
        ReportPeriod(ReportPeriodKind.monthly, DateTime(2024, 2)).to.day,
        29,
      );
      expect(
        ReportPeriod(ReportPeriodKind.weekly, DateTime(2027, 1, 1)).from,
        DateTime(2026, 12, 28),
      );
    });
    test('exact monetary parser supports negative and large values', () {
      expect(parseMoneyMinorUnits('-0.01'), BigInt.from(-1));
      expect(
        parseMoneyMinorUnits('9999999999999.99'),
        BigInt.parse('999999999999999'),
      );
      expect(() => parseMoneyMinorUnits('1.234'), throwsFormatException);
    });
  });

  group('Strict reporting contracts', () {
    test('unwraps overview, cash-flow, category and goal reports', () async {
      final repository = ApiReportsRepository(_client(_response));
      final period = ReportPeriod(
        ReportPeriodKind.weekly,
        DateTime(2026, 11, 17),
      );
      expect(
        (await repository.overview(period)).totalCurrentBalance,
        '3000.00',
      );
      final cash = await repository.cashFlow(period);
      expect(cash.series.length, 2);
      expect(cash.totalExpense, '100.00');
      final categories = await repository.categories(period);
      expect(categories.roots.single.children.single.directAmount, '40.00');
      final goals = await repository.savingGoals(period);
      expect(goals.goals.single.planningStatus, 'ON_TRACK');
    });

    test('rejects malformed 200 envelopes and unknown goal enums', () async {
      final malformed = ApiReportsRepository(
        _client(
          (_) => {
            'success': true,
            'data': <String, dynamic>{},
            'message': 'ok',
          },
        ),
      );
      final period = ReportPeriod(ReportPeriodKind.daily, DateTime(2026, 1, 1));
      await expectLater(malformed.cashFlow(period), throwsFormatException);
      await expectLater(malformed.categories(period), throwsFormatException);
      await expectLater(malformed.savingGoals(period), throwsFormatException);
      expect(
        () =>
            GoalReportItem.fromJson({..._goal(), 'planning_status': 'UNKNOWN'}),
        throwsFormatException,
      );
    });

    test('sends expense type and never sends group_by week', () async {
      final queries = <Map<String, dynamic>>[];
      final repository = ApiReportsRepository(
        _client((options) {
          queries.add(Map<String, dynamic>.from(options.queryParameters));
          return _response(options);
        }),
      );
      await repository.categories(
        ReportPeriod(ReportPeriodKind.weekly, DateTime(2026, 11, 17)),
      );
      expect(queries.single['type'], 'EXPENSE');
      expect(queries.single['group_by'], 'day');
      expect(queries.single.values, isNot(contains('week')));
    });
  });

  test('controller rejects a stale period response', () async {
    final first = Completer<CashFlowReport>();
    final repository = _DeferredReports(first);
    final container = ProviderContainer(
      overrides: [reportsRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    final controller = container.read(analyticsControllerProvider.notifier);
    final oldLoad = controller.load();
    final newLoad = controller.changeKind(ReportPeriodKind.yearly);
    await newLoad;
    first.complete(_cash('999.00'));
    await oldLoad;
    expect(
      container.read(analyticsControllerProvider).period.kind,
      ReportPeriodKind.yearly,
    );
    expect(
      container.read(analyticsControllerProvider).cashFlow.value!.totalIncome,
      '2.00',
    );
  });

  test(
    'refresh signals remain selective across transaction and goal changes',
    () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(reportRefreshSignalProvider.notifier);
      notifier.transaction(expense: false);
      var signal = container.read(reportRefreshSignalProvider);
      expect(
        (signal.overview, signal.cashFlow, signal.categories, signal.goals),
        (1, 1, 0, 0),
      );
      notifier.transaction(expense: true);
      signal = container.read(reportRefreshSignalProvider);
      expect(
        (signal.overview, signal.cashFlow, signal.categories, signal.goals),
        (2, 2, 1, 0),
      );
      notifier.goal();
      signal = container.read(reportRefreshSignalProvider);
      expect(
        (signal.overview, signal.cashFlow, signal.categories, signal.goals),
        (2, 2, 1, 1),
      );
      notifier.goal(completion: true);
      signal = container.read(reportRefreshSignalProvider);
      expect(
        (signal.overview, signal.cashFlow, signal.categories, signal.goals),
        (3, 3, 2, 2),
      );
    },
  );

  group('Analytics widgets', () {
    testWidgets(
      'chart handles zero, income-only, expense and large values accessibly',
      (tester) async {
        final points = [
          const CashFlowPoint(
            period: '2026-11-01',
            income: '0.00',
            expense: '0.00',
            net: '0.00',
          ),
          const CashFlowPoint(
            period: '2026-11-02',
            income: '9999999999999.99',
            expense: '5.00',
            net: '9999999999994.99',
          ),
        ];
        await tester.pumpWidget(
          MaterialApp(
            theme: FinMateTheme.light(),
            home: Scaffold(body: IncomeExpenseChart(points: points)),
          ),
        );
        expect(find.byKey(const Key('cash-flow-chart-scroll')), findsOneWidget);
        expect(find.byType(CustomPaint), findsWidgets);
        expect(find.bySemanticsLabel(RegExp('income')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('chart reveals a non-zero bucket at the end of the period', (
      tester,
    ) async {
      final points = List.generate(
        31,
        (index) => CashFlowPoint(
          period: '2026-11-${(index + 1).toString().padLeft(2, '0')}',
          income: index == 30 ? '3000000.00' : '0.00',
          expense: index == 30 ? '225000.00' : '0.00',
          net: index == 30 ? '2775000.00' : '0.00',
        ),
      );
      await tester.binding.setSurfaceSize(const Size(393, 852));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          theme: FinMateTheme.light(),
          home: Scaffold(body: IncomeExpenseChart(points: points)),
        ),
      );
      await tester.pumpAndSettle();

      final scrollable = tester.state<ScrollableState>(
        find.descendant(
          of: find.byKey(const Key('cash-flow-chart-scroll')),
          matching: find.byType(Scrollable),
        ),
      );
      expect(scrollable.position.pixels, greaterThan(0));
      expect(scrollable.position.pixels, scrollable.position.maxScrollExtent);
      expect(find.bySemanticsLabel(RegExp('3,000,000')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'category roots render aggregate once and show hierarchy metadata',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: FinMateTheme.light(),
            home: Scaffold(
              body: CategoryBreakdown(
                report: CategoryReport.fromJson(_categories()),
              ),
            ),
          ),
        );
        expect(find.text('Housing'), findsOneWidget);
        expect(find.textContaining('1 subcategories'), findsOneWidget);
        expect(find.text('Rent'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    for (final size in const [Size(360, 800), Size(393, 852), Size(412, 917)]) {
      testWidgets(
        'complete Analytics screen scrolls without overflow at ${size.width}x${size.height}',
        (tester) async {
          await tester.binding.setSurfaceSize(size);
          addTearDown(() => tester.binding.setSurfaceSize(null));
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                reportsRepositoryProvider.overrideWithValue(
                  _ImmediateReports(),
                ),
              ],
              child: MaterialApp(
                theme: FinMateTheme.light(),
                home: const AnalyticsScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Analysis'), findsOneWidget);
          await tester.scrollUntilVisible(
            find.byKey(const Key('analytics-budgets-entry')),
            500,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          expect(
            find.byKey(const Key('analytics-budgets-entry')),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('analytics-goals-entry')),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}

ApiClient _client(Map<String, dynamic> Function(RequestOptions) response) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) => handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: response(options),
        ),
      ),
    ),
  );
  return ApiClient(dio);
}

Map<String, dynamic> _response(RequestOptions options) {
  final data = switch (options.path) {
    '/reports/overview' => {
      'current_snapshot': {
        'total_current_balance': '3000.00',
        'total_reserved_balance': '500.00',
        'total_available_balance': '2500.00',
      },
    },
    '/reports/categories' => _categories(),
    '/reports/saving-goals' => {
      'goals': [_goal()],
    },
    _ => _cashJson(),
  };
  return {'success': true, 'data': data, 'message': 'ok'};
}

Map<String, dynamic> _cashJson({String income = '200.00'}) => {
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
Map<String, dynamic> _categories() => {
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
Map<String, dynamic> _goal() => {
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
CashFlowReport _cash(String income) =>
    CashFlowReport.fromJson(_cashJson(income: income));
OverviewReport _overview() => OverviewReport.fromJson(
  _response(RequestOptions(path: '/reports/overview'))['data']
      as Map<String, dynamic>,
);
CategoryReport _category() => CategoryReport.fromJson(_categories());
SavingGoalsReport _goals() => SavingGoalsReport.fromJson({
  'goals': [_goal()],
});

class _ImmediateReports implements ReportsRepository {
  @override
  Future<RecurringReport> recurring() => throw UnimplementedError();
  @override
  Future<CategoryReport> categories(ReportPeriod period) async => _category();
  @override
  Future<CashFlowReport> cashFlow(ReportPeriod period) async => _cash('200.00');
  @override
  Future<OverviewReport> overview(ReportPeriod period) async => _overview();
  @override
  Future<SavingGoalsReport> savingGoals(ReportPeriod period) async => _goals();
}

class _DeferredReports extends _ImmediateReports {
  _DeferredReports(this.first);
  final Completer<CashFlowReport> first;
  int cashCalls = 0;
  @override
  Future<CashFlowReport> cashFlow(ReportPeriod period) =>
      cashCalls++ == 0 ? first.future : Future.value(_cash('2.00'));
}
