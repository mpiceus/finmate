import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../../accounts/presentation/widgets/account_widgets.dart';
import '../providers/analytics_controller.dart';
import '../widgets/analytics_widgets.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});
  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(analyticsControllerProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(reportRefreshSignalProvider, (old, next) {
      if (old != null) {
        ref
            .read(analyticsControllerProvider.notifier)
            .refreshSections(old, next);
      }
    });
    final state = ref.watch(analyticsControllerProvider);
    final controller = ref.read(analyticsControllerProvider.notifier);
    return Scaffold(
      backgroundColor: FinMateColors.babyBlue,
      body: Column(
        children: [
          const AccountsHeader(title: 'Analysis', showNotification: true),
          Expanded(
            child: FinMateContentSurface(
              child: RefreshIndicator(
                onRefresh: () => controller.load(refresh: true),
                child: ListView(
                  key: const PageStorageKey('analytics-scroll'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(28, 32, 28, 118),
                  children: [
                    ReportPeriodSelector(
                      period: state.period,
                      onKind: controller.changeKind,
                      onMove: controller.move,
                    ),
                    const SizedBox(height: 20),
                    state.overview.when(
                      data: (value) => FinancialOverviewCard(overview: value),
                      loading: () => const _Skeleton(height: 120),
                      error: (_, _) => ReportError(onRetry: controller.load),
                    ),
                    const SizedBox(height: 24),
                    SectionCard(
                      title: 'Income & Expenses',
                      child: state.cashFlow.when(
                        data: (value) => Column(
                          children: [
                            IncomeExpenseChart(points: value.series),
                            const SizedBox(height: 14),
                            CashFlowSummary(report: value),
                            if (value.futureCount > 0)
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Text(
                                  '${value.futureCount} future transaction(s) are excluded from actual totals.',
                                  style: const TextStyle(
                                    color: FinMateColors.textMuted,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        loading: () => const _Skeleton(height: 330),
                        error: (_, _) => ReportError(onRetry: controller.load),
                      ),
                    ),
                    const SizedBox(height: 28),
                    SectionCard(
                      title: 'Expense Categories',
                      child: state.categories.when(
                        data: (value) => CategoryBreakdown(report: value),
                        loading: () => const _Skeleton(height: 190),
                        error: (_, _) => ReportError(onRetry: controller.load),
                      ),
                    ),
                    const SizedBox(height: 28),
                    SectionCard(
                      title: 'My Targets',
                      child: state.goals.when(
                        data: (value) => GoalProgressSection(
                          report: value,
                          onGoal: (id) => context.push('/goals/$id'),
                        ),
                        loading: () => const _Skeleton(height: 180),
                        error: (_, _) => ReportError(onRetry: controller.load),
                      ),
                    ),
                    const SizedBox(height: 28),
                    SectionCard(
                      title: 'Financial Planning',
                      child: Row(
                        children: [
                          Expanded(
                            child: _PlanningEntry(
                              key: const Key('analytics-budgets-entry'),
                              icon: Icons.account_balance_wallet_outlined,
                              label: 'Budgets',
                              onTap: () => context.push('/budgets'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _PlanningEntry(
                              key: const Key('analytics-goals-entry'),
                              icon: Icons.savings_outlined,
                              label: 'Saving Goals',
                              onTap: () => context.push('/goals'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.height});
  final double height;
  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: BoxDecoration(
      color: FinMateColors.lighterBlue,
      borderRadius: BorderRadius.circular(24),
    ),
    alignment: Alignment.center,
    child: const CircularProgressIndicator(strokeWidth: 2),
  );
}

class _PlanningEntry extends StatelessWidget {
  const _PlanningEntry({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: FinMateColors.lighterBlue,
    borderRadius: BorderRadius.circular(20),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 92,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: FinMateColors.oceanBlue),
            const SizedBox(height: 8),
            FittedBox(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
