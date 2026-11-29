import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../data/models/saving_goal.dart';

class SavingGoalCard extends StatelessWidget {
  const SavingGoalCard({required this.goal, required this.onTap, super.key});
  final SavingGoal goal;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: FinMateColors.lighterBlue,
    borderRadius: BorderRadius.circular(24),
    child: InkWell(
      key: Key('saving-goal-card-${goal.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.savings_outlined),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    goal.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                GoalStatusPill(goal.status),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: goalProgress(goal.summary.progressPercentage),
                minHeight: 10,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 7),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${goal.summary.progressPercentage}% saved'),
                Text(
                  planningLabel(goal.summary.planningStatus),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: GoalAmount(
                    label: 'Saved',
                    value: goal.summary.savedAmount,
                  ),
                ),
                Expanded(
                  child: GoalAmount(label: 'Target', value: goal.targetAmount),
                ),
                Expanded(
                  child: GoalAmount(
                    label: 'Remaining',
                    value: goal.summary.remainingAmount,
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

class GoalAmount extends StatelessWidget {
  const GoalAmount({required this.label, required this.value, super.key});
  final String label, value;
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

class GoalStatusPill extends StatelessWidget {
  const GoalStatusPill(this.status, {super.key});
  final SavingGoalStatus status;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: status == SavingGoalStatus.inProgress
          ? const Color(0xFFD8F5DE)
          : const Color(0xFFE7E7E7),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      statusLabel(status),
      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
    ),
  );
}

class GoalStatePanel extends StatelessWidget {
  const GoalStatePanel({
    required this.title,
    required this.message,
    this.onRetry,
    super.key,
  });
  final String title, message;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.savings_outlined,
            size: 50,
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

class GoalLabeledField extends StatelessWidget {
  const GoalLabeledField({required this.label, required this.child, super.key});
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

double goalProgress(String value) =>
    ((double.tryParse(value) ?? 0) / 100).clamp(0, 1);
String statusLabel(SavingGoalStatus value) => switch (value) {
  SavingGoalStatus.inProgress => 'In Progress',
  SavingGoalStatus.completed => 'Completed',
  SavingGoalStatus.cancelled => 'Cancelled',
};
String planningLabel(GoalPlanningStatus value) => switch (value) {
  GoalPlanningStatus.onTrack => 'On track',
  GoalPlanningStatus.targetReached => 'Target reached',
  GoalPlanningStatus.overdue => 'Overdue',
  GoalPlanningStatus.atRisk => 'At risk',
  GoalPlanningStatus.notFeasible => 'Not feasible',
  GoalPlanningStatus.completed => 'Completed',
  GoalPlanningStatus.cancelled => 'Cancelled',
};
