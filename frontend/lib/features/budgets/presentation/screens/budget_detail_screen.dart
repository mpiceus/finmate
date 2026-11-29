import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../../accounts/presentation/widgets/account_widgets.dart';
import '../../data/models/budget.dart';
import '../providers/budgets_controller.dart';
import '../widgets/budget_widgets.dart';

class BudgetDetailScreen extends ConsumerWidget {
  const BudgetDetailScreen({required this.budgetId, super.key});
  final int budgetId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(budgetDetailProvider(budgetId));
    return Scaffold(
      backgroundColor: FinMateColors.babyBlue,
      body: Column(
        children: [
          AccountsHeader(
            title: 'Budget Detail',
            onBack: () =>
                context.canPop() ? context.pop() : context.go('/budgets'),
          ),
          Expanded(
            child: FinMateContentSurface(
              child: detail.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => BudgetStatePanel(
                  title: 'Budget Not Available',
                  message: 'This budget could not be loaded.',
                  onRetry: () => ref.invalidate(budgetDetailProvider(budgetId)),
                ),
                data: (budget) => _Detail(budget: budget),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.budget});
  final Budget budget;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final refreshed = ref.watch(budgetSummaryProvider(budget.id));
    final summary = refreshed.asData?.value ?? budget.summary;
    return ListView(
      padding: const EdgeInsets.fromLTRB(23, 25, 23, 40),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                budget.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            Chip(
              label: Text(
                budget.status == BudgetStatus.active ? 'ACTIVE' : 'INACTIVE',
              ),
            ),
          ],
        ),
        Text('${_date(budget.startDate)} – ${_date(budget.endDate)}'),
        if (budget.hasEnded)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'This period has ended. Editing may change historical summaries.',
              style: TextStyle(
                color: Color(0xFF9A6700),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        const SizedBox(height: 20),
        if (summary == null)
          BudgetStatePanel(
            title: 'Summary Unavailable',
            message: 'Refresh the authoritative budget summary.',
            onRetry: () => ref.invalidate(budgetSummaryProvider(budget.id)),
          )
        else ...[
          BudgetAllocationBar(summary: summary),
          const SizedBox(height: 18),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 1.55,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: [
              BudgetMetric(
                label: 'Budget Limit',
                value: FinMateFormatters.money(summary.limitAmount),
                emphasized: true,
              ),
              BudgetMetric(
                label: 'Actual Spending',
                value: FinMateFormatters.money(summary.spentAmount),
              ),
              BudgetMetric(
                label: 'Remaining',
                value: FinMateFormatters.money(summary.remainingAmount),
              ),
              BudgetMetric(
                label: 'Usage',
                value: '${summary.usagePercentage}%',
              ),
              BudgetMetric(
                label: 'Goal Allocation',
                value: FinMateFormatters.money(summary.totalGoalAllocation),
              ),
              BudgetMetric(
                label: 'Effective Budget',
                value: FinMateFormatters.money(summary.effectiveBudget),
              ),
              BudgetMetric(
                label: 'Effective Remaining',
                value: FinMateFormatters.money(
                  summary.remainingEffectiveBudget,
                ),
              ),
              BudgetMetric(
                label: 'Remaining Days',
                value: '${summary.remainingBudgetDays}',
              ),
            ],
          ),
          const SizedBox(height: 10),
          BudgetMetric(
            label: 'Daily Spending Capacity',
            value: summary.dailySpendingCapacity == null
                ? 'Not available'
                : FinMateFormatters.money(summary.dailySpendingCapacity!),
          ),
          if (summary.goalAllocations.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'Goal Allocations',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final item in summary.goalAllocations)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: FinMateColors.lighterBlue,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  item.entries.map((e) => '${e.key}: ${e.value}').join('\n'),
                ),
              ),
          ],
          if (summary.goalAllocationHistoricalSnapshot != null) ...[
            const SizedBox(height: 14),
            Text(
              'Historical Goal Allocation',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text('${summary.goalAllocationHistoricalSnapshot}'),
          ],
          if (summary.planningWarnings.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'Planning Warnings',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final warning in summary.planningWarnings)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.warning_amber_rounded),
                title: Text(warning.message),
                subtitle: Text(warning.suggestion),
              ),
          ],
        ],
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => ref.invalidate(budgetSummaryProvider(budget.id)),
          icon: const Icon(Icons.refresh),
          label: const Text('Refresh Summary'),
        ),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: () => context.push('/budgets/${budget.id}/edit'),
          child: const Text('Edit Budget'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => _changeStatus(context, ref),
          child: Text(
            budget.status == BudgetStatus.active
                ? 'Deactivate Budget'
                : 'Reactivate Budget',
          ),
        ),
      ],
    );
  }

  Future<void> _changeStatus(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          budget.status == BudgetStatus.active
              ? 'Deactivate Budget?'
              : 'Reactivate Budget?',
        ),
        content: Text(
          budget.status == BudgetStatus.active
              ? 'The historical record will be kept. This action does not change transactions.'
              : 'Reactivation may conflict with another active budget period.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final controller = ref.read(budgetMutationProvider.notifier);
    final ok = budget.status == BudgetStatus.active
        ? await controller.deactivate(budget)
        : await controller.reactivate(budget) != null;
    if (!context.mounted) return;
    if (ok) {
      context.go('/budgets');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'The change could not be confirmed. Your data was not retried.',
          ),
        ),
      );
    }
  }
}

String _date(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
