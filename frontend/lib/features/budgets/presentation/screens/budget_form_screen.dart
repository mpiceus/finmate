import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../../accounts/presentation/widgets/account_widgets.dart';
import '../../data/models/budget.dart';
import '../providers/budgets_controller.dart';
import '../widgets/budget_widgets.dart';

class BudgetFormScreen extends ConsumerStatefulWidget {
  const BudgetFormScreen({this.budget, super.key});
  final Budget? budget;
  @override
  ConsumerState<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends ConsumerState<BudgetFormScreen> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _amount;
  late final TextEditingController _threshold;
  @override
  void initState() {
    super.initState();
    final draft = widget.budget == null
        ? const BudgetDraft()
        : BudgetDraft.fromBudget(widget.budget!);
    _name = TextEditingController(text: draft.name);
    _amount = TextEditingController(text: draft.limitAmount);
    _threshold = TextEditingController(
      text: widget.budget == null ? '' : draft.alertThreshold,
    );
    Future.microtask(() {
      if (mounted) {
        ref
            .read(budgetMutationProvider.notifier)
            .setDraft(draft.copyWith(alertThreshold: _threshold.text));
      }
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _threshold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(budgetMutationProvider);
    final draft = state.draft;
    final editing = widget.budget != null;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: FinMateColors.babyBlue,
      body: Column(
        children: [
          AccountsHeader(
            title: editing ? 'Edit Budget' : 'Create Budget',
            onBack: () =>
                context.canPop() ? context.pop() : context.go('/budgets'),
          ),
          Expanded(
            child: FinMateContentSurface(
              child: Form(
                key: _key,
                child: ListView(
                  key: const Key('budget-form-scroll'),
                  padding: const EdgeInsets.fromLTRB(23, 24, 23, 180),
                  children: [
                    if (editing && widget.budget!.hasEnded)
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF2CC),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Text(
                          'This budget period has ended. Editing it may change historical summaries.',
                        ),
                      ),
                    if (state.error != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        key: const Key('budget-form-error'),
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE5E5),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          state.isOutcomeUnknown
                              ? 'The result is not confirmed. Refresh Budgets before submitting again.'
                              : state.error is ConflictApiException
                              ? 'This period conflicts with an existing active budget. Edit the dates or return to the list.'
                              : (state.error as ApiException?)?.message ??
                                    'Could not complete the request.',
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    BudgetLabeledField(
                      label: 'Budget Name',
                      child: TextFormField(
                        key: const Key('budget-name'),
                        controller: _name,
                        decoration: InputDecoration(
                          hintText: 'e.g. November plan',
                          errorText: _first(state.validationErrors, 'name'),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Budget name is required.'
                            : null,
                        onChanged: (v) => _update(draft.copyWith(name: v)),
                      ),
                    ),
                    const SizedBox(height: 13),
                    BudgetLabeledField(
                      label: 'Limit Amount',
                      child: TextFormField(
                        key: const Key('budget-limit'),
                        controller: _amount,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          prefixText: '₫ ',
                          hintText: '0',
                          errorText: _first(
                            state.validationErrors,
                            'limit_amount',
                          ),
                        ),
                        validator: _positiveMoney,
                        onChanged: (v) =>
                            _update(draft.copyWith(limitAmount: v)),
                      ),
                    ),
                    const SizedBox(height: 13),
                    Row(
                      children: [
                        Expanded(
                          child: _DateField(
                            label: 'Start Date',
                            value: draft.startDate,
                            error: _first(state.validationErrors, 'start_date'),
                            onTap: () => _pick(true, draft),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _DateField(
                            label: 'End Date',
                            value: draft.endDate,
                            error: _first(state.validationErrors, 'end_date'),
                            onTap: () => _pick(false, draft),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: () => _preset(draft, 0),
                          child: const Text('This Month'),
                        ),
                        OutlinedButton(
                          onPressed: () => _preset(draft, 1),
                          child: const Text('Next Month'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 13),
                    BudgetLabeledField(
                      label: 'Alert Threshold (optional)',
                      child: TextFormField(
                        key: const Key('budget-threshold'),
                        controller: _threshold,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          suffixText: '%',
                          hintText: 'Server default: 80',
                          errorText: _first(
                            state.validationErrors,
                            'alert_threshold',
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return null;
                          final n = num.tryParse(v);
                          return n == null || n < 0 || n > 100
                              ? 'Enter a value from 0 to 100.'
                              : null;
                        },
                        onChanged: (v) =>
                            _update(draft.copyWith(alertThreshold: v)),
                      ),
                    ),
                    const SizedBox(height: 22),
                    FinMateActionButton(
                      label: editing ? 'Save Changes' : 'Create Budget',
                      loading: state.isSubmitting,
                      onPressed: state.isSubmitting
                          ? null
                          : () => _submit(context, draft),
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

  void _update(BudgetDraft draft) =>
      ref.read(budgetMutationProvider.notifier).setDraft(draft);
  Future<void> _pick(bool start, BudgetDraft draft) async {
    final value = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDate: (start ? draft.startDate : draft.endDate) ?? DateTime.now(),
    );
    if (value != null) {
      _update(
        start
            ? draft.copyWith(startDate: value)
            : draft.copyWith(endDate: value),
      );
    }
  }

  void _preset(BudgetDraft draft, int offset) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month + offset, 1);
    final end = DateTime(now.year, now.month + offset + 1, 0);
    _update(draft.copyWith(startDate: start, endDate: end));
  }

  Future<void> _submit(BuildContext context, BudgetDraft draft) async {
    if (!_key.currentState!.validate()) return;
    if (draft.startDate == null || draft.endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a start and end date.')),
      );
      return;
    }
    if (draft.endDate!.isBefore(draft.startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End date must be on or after start date.'),
        ),
      );
      return;
    }
    final controller = ref.read(budgetMutationProvider.notifier);
    final result = widget.budget == null
        ? await controller.create()
        : await controller.update(widget.budget!);
    if (result != null && context.mounted) context.go('/budgets');
  }
}

class EditBudgetScreen extends ConsumerWidget {
  const EditBudgetScreen({required this.budgetId, super.key});
  final int budgetId;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(budgetDetailProvider(budgetId))
      .when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (_, _) => Scaffold(
          body: BudgetStatePanel(
            title: 'Unable to Edit',
            message: 'The budget could not be loaded.',
            onRetry: () => ref.invalidate(budgetDetailProvider(budgetId)),
          ),
        ),
        data: (budget) => BudgetFormScreen(budget: budget),
      );
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
    this.error,
  });
  final String label;
  final DateTime? value;
  final VoidCallback onTap;
  final String? error;
  @override
  Widget build(BuildContext context) => BudgetLabeledField(
    label: label,
    child: InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          errorText: error,
          suffixIcon: const Icon(Icons.calendar_month),
        ),
        child: Text(value == null ? 'Select' : FinMateFormatters.date(value!)),
      ),
    ),
  );
}

String? _first(Map<String, List<String>> errors, String key) {
  final values = errors[key];
  return values == null || values.isEmpty ? null : values.first;
}

String? _positiveMoney(String? value) {
  final text = value?.trim() ?? '';
  if (!RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(text) ||
      RegExp(r'^0+(?:\.0+)?$').hasMatch(text)) {
    return 'Enter a positive amount with up to 2 decimals.';
  }
  return null;
}
