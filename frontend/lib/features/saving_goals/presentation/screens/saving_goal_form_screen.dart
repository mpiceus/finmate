import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../../accounts/presentation/widgets/account_widgets.dart';
import '../../data/models/saving_goal.dart';
import '../providers/saving_goals_controller.dart';
import '../widgets/saving_goal_widgets.dart';

class SavingGoalFormScreen extends ConsumerStatefulWidget {
  const SavingGoalFormScreen({this.goal, super.key});
  final SavingGoal? goal;
  @override
  ConsumerState<SavingGoalFormScreen> createState() =>
      _SavingGoalFormScreenState();
}

class _SavingGoalFormScreenState extends ConsumerState<SavingGoalFormScreen> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _name, _target, _description;
  late SavingGoalDraft _draft;
  @override
  void initState() {
    super.initState();
    _draft = widget.goal == null
        ? SavingGoalDraft(startDate: DateTime.now())
        : SavingGoalDraft.fromGoal(widget.goal!);
    _name = TextEditingController(text: _draft.name);
    _target = TextEditingController(text: _draft.targetAmount);
    _description = TextEditingController(text: _draft.description);
    Future.microtask(
      () => ref.read(goalMutationProvider.notifier).setGoalDraft(_draft),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _description.dispose();
    super.dispose();
  }

  void _sync() {
    _draft = _draft.copyWith(
      name: _name.text,
      targetAmount: _target.text,
      description: _description.text,
    );
    ref.read(goalMutationProvider.notifier).setGoalDraft(_draft);
  }

  Future<void> _date(bool deadline) async {
    final value = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDate:
          (deadline ? _draft.deadline : _draft.startDate) ?? DateTime.now(),
    );
    if (value != null) {
      setState(() {
        _draft = deadline
            ? _draft.copyWith(deadline: value)
            : _draft.copyWith(startDate: value);
        _sync();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mutation = ref.watch(goalMutationProvider);
    return Scaffold(
      backgroundColor: FinMateColors.babyBlue,
      body: Column(
        children: [
          AccountsHeader(
            title: widget.goal == null ? 'Create Goal' : 'Edit Goal',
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
                    28,
                    23,
                    MediaQuery.viewInsetsOf(context).bottom + 40,
                  ),
                  children: [
                    GoalLabeledField(
                      label: 'Goal Name',
                      child: TextFormField(
                        controller: _name,
                        onChanged: (_) => _sync(),
                        validator: (v) => (v ?? '').trim().isEmpty
                            ? 'Name is required.'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GoalLabeledField(
                      label: 'Target Amount',
                      child: TextFormField(
                        controller: _target,
                        onChanged: (_) => _sync(),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: _money,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GoalLabeledField(
                      label: 'Start Date',
                      child: _dateBox(_draft.startDate, () => _date(false)),
                    ),
                    const SizedBox(height: 16),
                    GoalLabeledField(
                      label: 'Optional Deadline',
                      child: _dateBox(
                        _draft.deadline,
                        () => _date(true),
                        clear: () => setState(() {
                          _draft = _draft.copyWith(clearDeadline: true);
                          _sync();
                        }),
                      ),
                    ),
                    const SizedBox(height: 16),
                    GoalLabeledField(
                      label: 'Description (optional)',
                      child: TextFormField(
                        controller: _description,
                        onChanged: (_) => _sync(),
                        maxLines: 3,
                      ),
                    ),
                    if (mutation.error != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        mutation.isOutcomeUnknown
                            ? 'The result is unknown. Refresh your goals before submitting again.'
                            : mutation.error.toString(),
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: mutation.isSubmitting
                          ? _disabled
                          : () async {
                              _sync();
                              if (!_key.currentState!.validate()) return;
                              if (_draft.startDate == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Select a start date.'),
                                  ),
                                );
                                return;
                              }
                              if (_draft.deadline != null &&
                                  _draft.deadline!.isBefore(
                                    _draft.startDate!,
                                  )) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Deadline must be on or after start date.',
                                    ),
                                  ),
                                );
                                return;
                              }
                              final result = widget.goal == null
                                  ? await ref
                                        .read(goalMutationProvider.notifier)
                                        .create()
                                  : await ref
                                        .read(goalMutationProvider.notifier)
                                        .update(widget.goal!);
                              if (result != null && context.mounted) {
                                context.pop();
                              }
                            },
                      child: Text(
                        mutation.isSubmitting ? 'Saving…' : 'Save Goal',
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

  Widget _dateBox(DateTime? value, VoidCallback tap, {VoidCallback? clear}) =>
      InputDecorator(
        decoration: InputDecoration(
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (value != null && clear != null)
                IconButton(onPressed: clear, icon: const Icon(Icons.clear)),
              IconButton(
                onPressed: tap,
                icon: const Icon(Icons.calendar_month),
              ),
            ],
          ),
        ),
        child: Text(value == null ? 'Select' : serializeGoalDate(value)),
      );
  void _disabled() {}
  String? _money(String? value) {
    final text = value?.trim() ?? '';
    return RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(text) &&
            !RegExp(r'^0+(?:\.0+)?$').hasMatch(text)
        ? null
        : 'Enter a positive amount with up to 2 decimals.';
  }
}

class EditSavingGoalScreen extends ConsumerWidget {
  const EditSavingGoalScreen({required this.goalId, super.key});
  final int goalId;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(savingGoalDetailProvider(goalId))
      .when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (_, _) => Scaffold(
          body: GoalStatePanel(
            title: 'Unable to Edit',
            message: 'The goal could not be loaded.',
            onRetry: () => ref.invalidate(savingGoalDetailProvider(goalId)),
          ),
        ),
        data: (goal) => SavingGoalFormScreen(goal: goal),
      );
}
