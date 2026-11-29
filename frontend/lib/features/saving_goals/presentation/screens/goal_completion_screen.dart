import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../../../core/widgets/account_identity.dart';
import '../../../accounts/presentation/widgets/account_widgets.dart';
import '../../../categories/data/models/category.dart';
import '../../../transactions/presentation/providers/transactions_controller.dart';
import '../../data/models/saving_goal.dart';
import '../providers/saving_goals_controller.dart';
import '../widgets/saving_goal_widgets.dart';

class GoalCompletionScreen extends ConsumerStatefulWidget {
  const GoalCompletionScreen({required this.goalId, super.key});
  final int goalId;
  @override
  ConsumerState<GoalCompletionScreen> createState() =>
      _GoalCompletionScreenState();
}

class _GoalCompletionScreenState extends ConsumerState<GoalCompletionScreen> {
  final _key = GlobalKey<FormState>();
  List<CompletionAllocation> _rows = const [CompletionAllocation()];
  @override
  Widget build(BuildContext context) {
    final goal = ref.watch(savingGoalDetailProvider(widget.goalId));
    final reservations = ref.watch(goalReservationsProvider);
    final lookups = ref.watch(transactionLookupsProvider);
    final mutation = ref.watch(goalMutationProvider);
    return Scaffold(
      backgroundColor: FinMateColors.babyBlue,
      body: Column(
        children: [
          AccountsHeader(
            title: 'Complete Goal',
            showNotification: false,
            onBack: () => context.pop(),
          ),
          Expanded(
            child: FinMateContentSurface(
              child: Form(
                key: _key,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 40),
                  children: [
                    goal.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (_, _) => const Text('Goal unavailable.'),
                      data: (g) => Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: FinMateColors.lighterBlue,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              g.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Reserved target: ${FinMateFormatters.money(g.summary.savedAmount)}',
                            ),
                            const Text(
                              'Completion creates actual EXPENSE transactions and releases all reservations.',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (reservations.hasValue && lookups.hasValue)
                      ..._allocationWidgets(
                        reservations.value!,
                        lookups.value!,
                      ),
                    if (reservations.isLoading || lookups.isLoading)
                      const Center(child: CircularProgressIndicator()),
                    if (reservations.hasError || lookups.hasError)
                      GoalStatePanel(
                        title: 'Completion data unavailable',
                        message: 'Accounts or categories could not be loaded.',
                        onRetry: () {
                          ref.invalidate(goalReservationsProvider);
                          ref.invalidate(transactionLookupsProvider);
                        },
                      ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => setState(
                        () => _rows = [..._rows, const CompletionAllocation()],
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Expense Allocation'),
                    ),
                    if (mutation.error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        mutation.isOutcomeUnknown
                            ? 'Completion result is unknown. Refresh the goal first; do not resubmit yet.'
                            : mutation.error.toString(),
                        style: const TextStyle(color: Colors.red),
                      ),
                      if (mutation.isOutcomeUnknown)
                        OutlinedButton.icon(
                          onPressed: () {
                            ref.invalidate(
                              savingGoalDetailProvider(widget.goalId),
                            );
                            ref.invalidate(
                              goalContributionsProvider(widget.goalId),
                            );
                            ref.invalidate(goalReservationsProvider);
                            context.pop();
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reconcile Goal Status'),
                        ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: mutation.isSubmitting
                          ? null
                          : () => _confirm(goal.asData?.value),
                      child: Text(
                        mutation.isSubmitting
                            ? 'Completing…'
                            : 'Review & Complete',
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

  List<Widget> _allocationWidgets(
    List<ReservationAccount> reservations,
    TransactionLookups lookups,
  ) {
    final categories = lookups.categories.values
        .where(
          (c) => c.type == CategoryType.expense && c.isAvailableForTransactions,
        )
        .toList();
    return [
      for (var i = 0; i < _rows.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Expense ${i + 1}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (_rows.length > 1)
                      IconButton(
                        onPressed: () =>
                            setState(() => _rows = [..._rows]..removeAt(i)),
                        icon: const Icon(Icons.close),
                      ),
                  ],
                ),
                DropdownButtonFormField<int>(
                  initialValue: _rows[i].accountId,
                  decoration: const InputDecoration(
                    labelText: 'Reserved Account',
                  ),
                  items: reservations
                      .where((a) => _positive(a.reservedBalance))
                      .map<DropdownMenuItem<int>>(
                        (a) => DropdownMenuItem(
                          value: a.accountId,
                          child: AccountIdentityTile(
                            identity: AccountIdentity.fromAccount(
                              lookups.accounts[a.accountId],
                              id: a.accountId,
                            ),
                            trailing: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Text(
                                FinMateFormatters.money(a.reservedBalance),
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => _set(i, _rows[i].copyWith(accountId: v)),
                  validator: (v) => v == null ? 'Select an account.' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _rows[i].categoryId,
                  decoration: const InputDecoration(
                    labelText: 'Expense Category',
                  ),
                  items: categories
                      .map(
                        (c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: (v) => _set(i, _rows[i].copyWith(categoryId: v)),
                  validator: (v) => v == null ? 'Select a category.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: _rows[i].amount,
                  decoration: const InputDecoration(
                    labelText: 'Expense Amount',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (v) => _set(i, _rows[i].copyWith(amount: v)),
                  validator: (v) =>
                      _positive(v ?? '') ? null : 'Enter a positive amount.',
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: _rows[i].note,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                  ),
                  onChanged: (v) => _set(i, _rows[i].copyWith(note: v)),
                ),
              ],
            ),
          ),
        ),
    ];
  }

  void _set(int i, CompletionAllocation value) =>
      setState(() => _rows = [..._rows]..[i] = value);
  Future<void> _confirm(SavingGoal? goal) async {
    if (goal == null || !goal.summary.targetReached) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('The goal must reach its target before completion.'),
        ),
      );
      return;
    }
    if (!_key.currentState!.validate()) return;
    final ok =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Complete this goal?'),
            content: Text(
              'This will create ${_rows.length} actual expense transaction(s), release reservations, and cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Back'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Complete'),
              ),
            ],
          ),
        ) ??
        false;
    if (!ok) return;
    final result = await ref
        .read(goalMutationProvider.notifier)
        .complete(widget.goalId, _rows);
    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Goal completed. ${result.transactions.length} transaction(s) created.',
          ),
        ),
      );
      context.go('/goals/${widget.goalId}');
    }
  }

  bool _positive(String value) =>
      RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(value) &&
      !RegExp(r'^0+(?:\.0+)?$').hasMatch(value);
}
