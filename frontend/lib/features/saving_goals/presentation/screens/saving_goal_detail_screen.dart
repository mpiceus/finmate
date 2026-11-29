import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../../accounts/presentation/widgets/account_widgets.dart';
import '../../data/models/saving_goal.dart';
import '../providers/saving_goals_controller.dart';
import '../widgets/saving_goal_widgets.dart';

class SavingGoalDetailScreen extends ConsumerWidget {
  const SavingGoalDetailScreen({required this.goalId, super.key});
  final int goalId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(savingGoalDetailProvider(goalId));
    return Scaffold(
      backgroundColor: FinMateColors.babyBlue,
      body: Column(
        children: [
          AccountsHeader(
            title: 'Goal Details',
            showNotification: false,
            onBack: () => context.pop(),
          ),
          Expanded(
            child: FinMateContentSurface(
              child: goal.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => GoalStatePanel(
                  title: 'Unable to load goal',
                  message: 'The goal could not be loaded.',
                  onRetry: () =>
                      ref.invalidate(savingGoalDetailProvider(goalId)),
                ),
                data: (value) => _content(context, ref, value),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref, SavingGoal goal) {
    final history = ref.watch(goalContributionsProvider(goal.id));
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(savingGoalDetailProvider(goal.id));
        ref.invalidate(goalContributionsProvider(goal.id));
        await ref.read(savingGoalDetailProvider(goal.id).future);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 26, 22, 45),
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: FinMateColors.lighterBlue,
                child: Icon(Icons.savings_outlined, size: 30),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    GoalStatusPill(goal.status),
                  ],
                ),
              ),
            ],
          ),
          if (goal.description?.isNotEmpty == true) ...[
            const SizedBox(height: 12),
            Text(goal.description!),
          ],
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: goalProgress(goal.summary.progressPercentage),
              minHeight: 13,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            '${goal.summary.progressPercentage}% · ${planningLabel(goal.summary.planningStatus)}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _metric(context, 'Target', goal.targetAmount),
              _metric(context, 'Saved', goal.summary.savedAmount),
              _metric(context, 'Remaining', goal.summary.remainingAmount),
              if (goal.summary.requiredDailySaving != null)
                _metric(
                  context,
                  'Daily Saving',
                  goal.summary.requiredDailySaving!,
                ),
            ],
          ),
          const SizedBox(height: 18),
          _info('Start Date', serializeGoalDate(goal.startDate)),
          _info(
            'Deadline',
            goal.deadline == null
                ? 'No deadline'
                : serializeGoalDate(goal.deadline!),
          ),
          if (goal.summary.remainingDays != null)
            _info('Remaining Days', '${goal.summary.remainingDays}'),
          if (goal.summary.forecastBasis != null)
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: FinMateColors.lighterBlue,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(goal.summary.forecastBasis!),
            ),
          if (goal.canMutate) ...[
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: () => context.push('/goals/${goal.id}/contribute'),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Savings'),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.push('/goals/${goal.id}/edit'),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
                if (goal.summary.targetReached)
                  FilledButton.icon(
                    onPressed: () => context.push('/goals/${goal.id}/complete'),
                    icon: const Icon(Icons.flag_outlined),
                    label: const Text('Complete'),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 26),
          Text(
            'Contribution History',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          history.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const GoalStatePanel(
              title: 'History unavailable',
              message: 'Pull to refresh and try again.',
            ),
            data: (items) => items.isEmpty
                ? const Text('No reservations or releases yet.')
                : Column(
                    children: items
                        .map(
                          (entry) =>
                              _historyTile(context, ref, goal, entry, items),
                        )
                        .toList(),
                  ),
          ),
          if (goal.canMutate) ...[
            const SizedBox(height: 24),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () => _cancel(context, ref, goal),
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Cancel Goal'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _metric(BuildContext context, String label, String value) => SizedBox(
    width: (MediaQuery.sizeOf(context).width - 54) / 2,
    child: Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: FinMateColors.lighterBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: GoalAmount(label: label, value: value),
    ),
  );
  Widget _info(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    ),
  );
  Widget _historyTile(
    BuildContext context,
    WidgetRef ref,
    SavingGoal goal,
    GoalContribution entry,
    List<GoalContribution> all,
  ) {
    final remaining = _remaining(entry, all);
    final releasable =
        !entry.isRelease && remaining > BigInt.zero && goal.canMutate;
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(entry.isRelease ? Icons.undo : Icons.add),
        ),
        title: Text(
          entry.isRelease ? 'Released Reserved Funds' : 'Reserved for Goal',
        ),
        subtitle: Text(
          '${serializeGoalDate(entry.date)}${entry.note == null ? '' : ' · ${entry.note}'}',
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${entry.isRelease ? '-' : '+'}${FinMateFormatters.money(entry.amount)}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            if (releasable)
              InkWell(
                onTap: () => _release(context, ref, goal, entry, remaining),
                child: const Text(
                  'Release',
                  style: TextStyle(color: FinMateColors.oceanBlue),
                ),
              ),
          ],
        ),
      ),
    );
  }

  BigInt _remaining(GoalContribution source, List<GoalContribution> all) {
    var cents = _cents(source.amount);
    for (final e in all) {
      if (e.isRelease && e.sourceContributionId == source.id) {
        cents -= _cents(e.amount);
      }
    }
    return cents;
  }

  BigInt _cents(String value) {
    final parts = value.split('.');
    return BigInt.parse(parts[0]) * BigInt.from(100) +
        BigInt.parse(
          (parts.length > 1 ? parts[1] : '').padRight(2, '0').substring(0, 2),
        );
  }

  Future<void> _release(
    BuildContext context,
    WidgetRef ref,
    SavingGoal goal,
    GoalContribution source,
    BigInt remaining,
  ) async {
    final amount =
        '${remaining ~/ BigInt.from(100)}.${(remaining % BigInt.from(100)).toString().padLeft(2, '0')}';
    final controller = TextEditingController(text: amount);
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Release Reserved Funds'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "This decreases the reservation and increases available balance. The account's current balance does not change.",
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Amount'),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Back'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Release'),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed || !context.mounted) return;
    final result = await ref
        .read(goalMutationProvider.notifier)
        .release(
          goal.id,
          source.id,
          ReleaseDraft(amount: controller.text, date: DateTime.now()),
        );
    if (result == null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Release was not confirmed. Refresh history before retrying.',
          ),
        ),
      );
    }
  }

  Future<void> _cancel(
    BuildContext context,
    WidgetRef ref,
    SavingGoal goal,
  ) async {
    final ok =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Cancel Goal?'),
            content: const Text(
              'All reserved funds will be released. Contribution history will be retained.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Keep Goal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Cancel Goal'),
              ),
            ],
          ),
        ) ??
        false;
    if (!ok) return;
    final success = await ref
        .read(goalMutationProvider.notifier)
        .cancel(goal.id);
    if (success && context.mounted) context.pop();
  }
}
