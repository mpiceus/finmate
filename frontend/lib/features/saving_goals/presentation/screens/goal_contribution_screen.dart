import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../../../core/widgets/account_identity.dart';
import '../../../accounts/data/models/account.dart';
import '../../../accounts/presentation/providers/accounts_controller.dart';
import '../../../accounts/presentation/widgets/account_widgets.dart';
import '../../data/models/saving_goal.dart';
import '../providers/saving_goals_controller.dart';
import '../widgets/saving_goal_widgets.dart';

class GoalContributionScreen extends ConsumerStatefulWidget {
  const GoalContributionScreen({required this.goalId, super.key});
  final int goalId;
  @override
  ConsumerState<GoalContributionScreen> createState() =>
      _GoalContributionScreenState();
}

class _GoalContributionScreenState
    extends ConsumerState<GoalContributionScreen> {
  final _key = GlobalKey<FormState>();
  final _amount = TextEditingController(), _note = TextEditingController();
  int? _accountId;
  DateTime? _date;
  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _sync() => ref
      .read(goalMutationProvider.notifier)
      .setContributionDraft(
        ContributionDraft(
          accountId: _accountId,
          amount: _amount.text,
          date: _date,
          note: _note.text,
        ),
      );
  @override
  Widget build(BuildContext context) {
    final reservations = ref.watch(goalReservationsProvider);
    final accountMetadata = ref.watch(accountLookupProvider);
    final mutation = ref.watch(goalMutationProvider);
    return Scaffold(
      backgroundColor: FinMateColors.babyBlue,
      body: Column(
        children: [
          AccountsHeader(
            title: 'Add Savings',
            showNotification: false,
            onBack: () => context.pop(),
          ),
          Expanded(
            child: FinMateContentSurface(
              child: Form(
                key: _key,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    23,
                    25,
                    23,
                    MediaQuery.viewInsetsOf(context).bottom + 40,
                  ),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: FinMateColors.lighterBlue,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        "Adding savings reserves money for this goal. Your account's current balance does not change.",
                      ),
                    ),
                    const SizedBox(height: 18),
                    reservations.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, _) => GoalStatePanel(
                        title: 'Accounts unavailable',
                        message: 'Refresh before adding savings.',
                        onRetry: () => ref.invalidate(goalReservationsProvider),
                      ),
                      data: (items) => accountMetadata.when(
                        loading: () => const LinearProgressIndicator(),
                        error: (_, _) => _reservationSelector(items, const {}),
                        data: (accounts) =>
                            _reservationSelector(items, accounts),
                      ),
                    ),
                    if (_accountId != null) ...[
                      const SizedBox(height: 10),
                      reservations.when(
                        data: (items) {
                          final a = items
                              .where((e) => e.accountId == _accountId)
                              .firstOrNull;
                          return a == null
                              ? const SizedBox.shrink()
                              : Row(
                                  children: [
                                    Expanded(
                                      child: GoalAmount(
                                        label: 'Current',
                                        value: a.currentBalance,
                                      ),
                                    ),
                                    Expanded(
                                      child: GoalAmount(
                                        label: 'Reserved',
                                        value: a.reservedBalance,
                                      ),
                                    ),
                                    Expanded(
                                      child: GoalAmount(
                                        label: 'Available',
                                        value: a.availableBalance,
                                      ),
                                    ),
                                  ],
                                );
                        },
                        loading: () => const SizedBox.shrink(),
                        error: (_, _) => const SizedBox.shrink(),
                      ),
                    ],
                    const SizedBox(height: 18),
                    GoalLabeledField(
                      label: 'Amount',
                      child: TextFormField(
                        controller: _amount,
                        onChanged: (_) => _sync(),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: _money,
                      ),
                    ),
                    const SizedBox(height: 18),
                    GoalLabeledField(
                      label: 'Contribution Date (optional)',
                      child: InkWell(
                        onTap: _pickDate,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            suffixIcon: Icon(Icons.calendar_month),
                          ),
                          child: Text(
                            _date == null ? 'Today' : serializeGoalDate(_date!),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    GoalLabeledField(
                      label: 'Note (optional)',
                      child: TextFormField(
                        controller: _note,
                        onChanged: (_) => _sync(),
                        maxLines: 3,
                      ),
                    ),
                    if (mutation.error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        mutation.isOutcomeUnknown
                            ? 'The result is not confirmed. Refresh the goal and contribution history before submitting again.'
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
                          label: const Text('Refresh Goal & History'),
                        ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: mutation.isSubmitting
                          ? null
                          : () async {
                              _sync();
                              if (!_key.currentState!.validate()) return;
                              final result = await ref
                                  .read(goalMutationProvider.notifier)
                                  .contribute(widget.goalId);
                              if (result != null && context.mounted) {
                                context.pop();
                              }
                            },
                      child: Text(
                        mutation.isSubmitting
                            ? 'Reserving…'
                            : 'Reserve for Goal',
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

  Widget _reservationSelector(
    List<ReservationAccount> items,
    Map<int, Account> accounts,
  ) => GoalLabeledField(
    label: 'Reservation Account',
    child: DropdownButtonFormField<int>(
      key: const Key('goal-contribution-account-selector'),
      initialValue: items.any((a) => a.accountId == _accountId)
          ? _accountId
          : null,
      isExpanded: true,
      itemHeight: 64,
      items: items
          .where((reservation) {
            final account = accounts[reservation.accountId];
            return account == null || account.isActive;
          })
          .map((reservation) {
            final account = accounts[reservation.accountId];
            final identity = account == null
                ? AccountIdentity(primary: reservation.accountName)
                : AccountIdentity.fromAccount(
                    account,
                    id: reservation.accountId,
                  );
            return DropdownMenuItem(
              value: reservation.accountId,
              child: AccountIdentityTile(identity: identity),
            );
          })
          .toList(),
      onChanged: (v) => setState(() {
        _accountId = v;
        _sync();
      }),
      validator: (v) => v == null ? 'Select an account.' : null,
    ),
  );

  Future<void> _pickDate() async {
    final result = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDate: _date ?? DateTime.now(),
    );
    if (result != null) {
      setState(() {
        _date = result;
        _sync();
      });
    }
  }

  String? _money(String? value) {
    final text = value?.trim() ?? '';
    return RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(text) &&
            !RegExp(r'^0+(?:\.0+)?$').hasMatch(text)
        ? null
        : 'Enter a positive amount with up to 2 decimals.';
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
