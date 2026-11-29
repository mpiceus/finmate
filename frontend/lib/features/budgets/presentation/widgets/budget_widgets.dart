import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../data/models/budget.dart';

class BudgetCard extends StatelessWidget {
  const BudgetCard({required this.budget, required this.onTap, super.key});
  final Budget budget;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final summary = budget.summary;
    return Material(
      color: FinMateColors.lighterBlue,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        key: Key('budget-card-${budget.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      budget.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  _StatusPill(budget: budget),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                '${_date(budget.startDate)} – ${_date(budget.endDate)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              if (summary != null) BudgetAllocationBar(summary: summary),
              const SizedBox(height: 13),
              Row(
                children: [
                  Expanded(
                    child: _Amount(label: 'Limit', value: budget.limitAmount),
                  ),
                  if (summary != null)
                    Expanded(
                      child: _Amount(
                        label: 'Spent',
                        value: summary.spentAmount,
                      ),
                    ),
                  if (summary != null)
                    Expanded(
                      child: _Amount(
                        label: 'Goal Allocation',
                        value: summary.totalGoalAllocation,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BudgetBarSegments {
  const BudgetBarSegments({
    required this.spentWeight,
    required this.goalWeight,
    required this.remainingWeight,
    required this.isOverAllocated,
  });

  factory BudgetBarSegments.fromSummary(BudgetSummary summary) {
    final limit = parseBudgetMoney(summary.limitAmount);
    final spent = _positive(parseBudgetMoney(summary.spentAmount));
    final goal = _positive(parseBudgetMoney(summary.totalGoalAllocation));
    final remaining = _positive(
      parseBudgetMoney(summary.remainingEffectiveBudget),
    );
    final represented = spent + goal + remaining;
    final denominator = represented > limit ? represented : limit;
    if (denominator <= BigInt.zero) {
      return const BudgetBarSegments(
        spentWeight: 0,
        goalWeight: 0,
        remainingWeight: 10000,
        isOverAllocated: false,
      );
    }

    var spentWeight = _weight(spent, denominator);
    var goalWeight = _weight(goal, denominator);
    var remainingWeight = _weight(remaining, denominator);
    final assigned = spentWeight + goalWeight + remainingWeight;
    final spare = 10000 - assigned;
    if (spare > 0) {
      if (remaining > BigInt.zero) {
        remainingWeight += spare;
      } else if (goal > BigInt.zero) {
        goalWeight += spare;
      } else if (spent > BigInt.zero) {
        spentWeight += spare;
      } else {
        remainingWeight = 10000;
      }
    }
    return BudgetBarSegments(
      spentWeight: spentWeight,
      goalWeight: goalWeight,
      remainingWeight: remainingWeight,
      isOverAllocated:
          parseBudgetMoney(summary.remainingEffectiveBudget) < BigInt.zero ||
          spent + goal > limit,
    );
  }

  final int spentWeight;
  final int goalWeight;
  final int remainingWeight;
  final bool isOverAllocated;
}

class BudgetAllocationBar extends StatelessWidget {
  const BudgetAllocationBar({required this.summary, super.key});
  final BudgetSummary summary;

  static const spendingColor = FinMateColors.primaryBlue;
  static const goalColor = Color(0xFFF2B84B);
  static const remainingColor = Color(0xFFDDE5E7);

  @override
  Widget build(BuildContext context) {
    final segments = BudgetBarSegments.fromSummary(summary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            key: const Key('budget-allocation-bar'),
            height: 12,
            decoration: BoxDecoration(
              color: remainingColor,
              border: segments.isOverAllocated
                  ? Border.all(color: FinMateColors.error, width: 1.5)
                  : null,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (segments.spentWeight > 0)
                  Expanded(
                    key: const Key('budget-spent-segment'),
                    flex: segments.spentWeight,
                    child: const ColoredBox(color: spendingColor),
                  ),
                if (segments.goalWeight > 0)
                  Expanded(
                    key: const Key('budget-goal-segment'),
                    flex: segments.goalWeight,
                    child: const ColoredBox(color: goalColor),
                  ),
                if (segments.remainingWeight > 0)
                  Expanded(
                    key: const Key('budget-remaining-segment'),
                    flex: segments.remainingWeight,
                    child: const ColoredBox(color: remainingColor),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Wrap(
          spacing: 12,
          runSpacing: 5,
          children: [
            _BudgetLegend(color: spendingColor, label: 'Actual Spending'),
            _BudgetLegend(color: goalColor, label: 'Goal Allocation'),
            _BudgetLegend(color: remainingColor, label: 'Effective Remaining'),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(child: Text('${summary.usagePercentage}% spent')),
            Text(
              _warningLabel(summary.warningStatus),
              style: TextStyle(
                color: _warningColor(summary.warningStatus),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          'Effective remaining: ${FinMateFormatters.money(summary.remainingEffectiveBudget)}',
          key: const Key('budget-effective-remaining-label'),
          style: TextStyle(
            color: segments.isOverAllocated
                ? FinMateColors.error
                : FinMateColors.textMuted,
            fontWeight: segments.isOverAllocated
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _BudgetLegend extends StatelessWidget {
  const _BudgetLegend({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 4),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

BigInt parseBudgetMoney(String value) {
  final match = RegExp(r'^([+-]?)(\d+)(?:\.(\d{1,2}))?$').firstMatch(value);
  if (match == null) throw FormatException('Invalid budget money: $value');
  final sign = match.group(1) == '-' ? -BigInt.one : BigInt.one;
  final whole = BigInt.parse(match.group(2)!);
  final fraction = (match.group(3) ?? '').padRight(2, '0');
  return sign * (whole * BigInt.from(100) + BigInt.parse(fraction));
}

BigInt _positive(BigInt value) => value < BigInt.zero ? BigInt.zero : value;
int _weight(BigInt amount, BigInt denominator) =>
    (amount * BigInt.from(10000) ~/ denominator).toInt();

class BudgetMetric extends StatelessWidget {
  const BudgetMetric({
    required this.label,
    required this.value,
    this.emphasized = false,
    super.key,
  });
  final String label;
  final String value;
  final bool emphasized;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: emphasized ? FinMateColors.babyBlue : FinMateColors.lighterBlue,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    ),
  );
}

class BudgetStatePanel extends StatelessWidget {
  const BudgetStatePanel({
    required this.title,
    required this.message,
    this.onRetry,
    super.key,
  });
  final String title;
  final String message;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.account_balance_wallet_outlined,
            size: 48,
            color: FinMateColors.textPrimary,
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ],
      ),
    ),
  );
}

class BudgetLabeledField extends StatelessWidget {
  const BudgetLabeledField({
    required this.label,
    required this.child,
    super.key,
  });
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 6),
      child,
    ],
  );
}

class _Amount extends StatelessWidget {
  const _Amount({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.bodySmall),
      Text(
        FinMateFormatters.money(value),
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    ],
  );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.budget});
  final Budget budget;
  @override
  Widget build(BuildContext context) {
    final text = budget.status == BudgetStatus.inactive
        ? 'Inactive'
        : budget.hasEnded
        ? 'Active · Ended'
        : 'Active';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: budget.status == BudgetStatus.active
            ? const Color(0xFFD8F5DE)
            : const Color(0xFFE7E7E7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

String _date(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
String _warningLabel(BudgetWarningStatus value) => switch (value) {
  BudgetWarningStatus.normal => 'On track',
  BudgetWarningStatus.warning => 'Warning',
  BudgetWarningStatus.exceeded => 'Exceeded',
};
Color _warningColor(BudgetWarningStatus value) => switch (value) {
  BudgetWarningStatus.normal => const Color(0xFF228B4B),
  BudgetWarningStatus.warning => const Color(0xFFB77700),
  BudgetWarningStatus.exceeded => const Color(0xFFB42318),
};
