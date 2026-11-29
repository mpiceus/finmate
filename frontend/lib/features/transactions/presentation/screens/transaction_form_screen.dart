import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../../accounts/data/models/account.dart';
import '../../../accounts/presentation/widgets/account_widgets.dart';
import '../../../categories/data/models/category.dart';
import '../../data/models/transaction.dart';
import '../providers/transactions_controller.dart';
import '../widgets/transaction_widgets.dart';

class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({this.transaction, super.key});
  final Transaction? transaction;
  @override
  ConsumerState<TransactionFormScreen> createState() =>
      _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _note;
  late final TextEditingController _location;
  late final TextEditingController _image;
  bool _optionalOpen = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.transaction == null
        ? TransactionDraft(date: DateTime.now())
        : TransactionDraft.fromTransaction(widget.transaction!);
    Future.microtask(() {
      if (mounted) {
        ref.read(transactionMutationProvider.notifier).updateDraft(initial);
      }
    });
    _amount = TextEditingController(text: initial.amount);
    _note = TextEditingController(text: initial.note);
    _location = TextEditingController(text: initial.location);
    _image = TextEditingController(text: initial.image);
    _optionalOpen = initial.location.isNotEmpty || initial.image.isNotEmpty;
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _location.dispose();
    _image.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mutation = ref.watch(transactionMutationProvider);
    final draft = mutation.draft;
    final lookups = ref.watch(transactionLookupsProvider);
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: FinMateColors.babyBlue,
      body: Column(
        children: [
          AccountsHeader(
            title: widget.transaction == null
                ? 'Add Transaction'
                : 'Edit Transaction',
            onBack: () => _returnFromForm(context),
          ),
          Expanded(
            child: FinMateContentSurface(
              child: lookups.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => TransactionStatePanel(
                  title: 'Unable to Load Form',
                  message: 'Accounts and categories could not be loaded.',
                  onRetry: () => ref.invalidate(transactionLookupsProvider),
                ),
                data: (values) => _form(
                  context,
                  draft,
                  mutation,
                  values.accounts.values.toList(),
                  values.categories.values.toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _form(
    BuildContext context,
    TransactionDraft draft,
    TransactionMutationState mutation,
    List<Account> accounts,
    List<Category> categories,
  ) {
    final editing = widget.transaction != null;
    final fieldErrors = mutation.validationErrors;
    final typedCategories = categories
        .where(
          (c) => draft.type == TransactionType.income
              ? c.type == CategoryType.income
              : c.type == CategoryType.expense,
        )
        .toList();
    return Form(
      key: _formKey,
      child: ListView(
        key: const Key('transaction-form-scroll'),
        padding: const EdgeInsets.fromLTRB(23, 24, 23, 40),
        children: [
          if (editing)
            Container(
              key: const Key('transaction-type-read-only'),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: FinMateColors.lighterBlue,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                '${draft.type.wireValue} · Type Locked\nTransaction type cannot be changed after creation.',
              ),
            )
          else
            TransactionTypeBar(
              value: draft.type,
              onChanged: (type) {
                ref
                    .read(transactionMutationProvider.notifier)
                    .updateDraft(
                      draft.copyWith(
                        type: type,
                        clearCategory: true,
                        clearDestination: type != TransactionType.transfer,
                      ),
                    );
              },
            ),
          if (mutation.error != null) ...[
            const SizedBox(height: 12),
            Container(
              key: const Key('transaction-form-error'),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE5E5),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                mutation.isOutcomeUnknown
                    ? 'The result is not confirmed. Refresh your transactions before submitting again.'
                    : (mutation.error as ApiException?)?.message ??
                          'Could not complete the request.',
              ),
            ),
          ],
          const SizedBox(height: 14),
          TransactionLabeledField(
            label: 'Amount',
            child: TextFormField(
              key: const Key('transaction-amount'),
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                hintText: '0',
                prefixText: '₫ ',
                errorText: _first(fieldErrors, 'amount'),
              ),
              validator: (v) =>
                  RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(v?.trim() ?? '') &&
                      !_zero(v!)
                  ? null
                  : 'Enter a positive amount with up to 2 decimal places.',
              onChanged: (v) => _update(draft.copyWith(amount: v)),
            ),
          ),
          const SizedBox(height: 12),
          TransactionAccountDropdown(
            label: draft.type == TransactionType.income
                ? 'Receiving Account'
                : 'Source Account',
            accounts: accounts,
            value: draft.accountId,
            excludedId: draft.destinationAccountId,
            errorText: _first(fieldErrors, 'account_id'),
            onChanged: (v) => _update(
              draft.copyWith(
                accountId: v,
                clearDestination: v == draft.destinationAccountId,
              ),
            ),
          ),
          if (draft.type == TransactionType.transfer) ...[
            const SizedBox(height: 12),
            TransactionAccountDropdown(
              label: 'Destination Account',
              accounts: accounts,
              value: draft.destinationAccountId,
              excludedId: draft.accountId,
              errorText: _first(fieldErrors, 'destination_account_id'),
              onChanged: (v) => _update(
                draft.copyWith(
                  destinationAccountId: v,
                  clearDestination: v == null,
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 12),
            TransactionCategoryDropdown(
              label: draft.type == TransactionType.income
                  ? 'Income Category'
                  : 'Expense Category',
              categories: typedCategories,
              value: draft.categoryId,
              errorText: _first(fieldErrors, 'category_id'),
              onChanged: (v) => _update(draft.copyWith(categoryId: v)),
            ),
          ],
          const SizedBox(height: 12),
          TransactionLabeledField(
            label: 'Transaction Date',
            child: InkWell(
              key: const Key('transaction-date'),
              onTap: () async {
                final selected = await showDatePicker(
                  context: context,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                  initialDate: draft.date ?? DateTime.now(),
                );
                if (selected != null) _update(draft.copyWith(date: selected));
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  errorText: _first(fieldErrors, 'transaction_date'),
                  suffixIcon: const Icon(Icons.calendar_month),
                ),
                child: Text(
                  draft.date == null
                      ? 'Select a date'
                      : FinMateFormatters.date(draft.date!),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TransactionLabeledField(
            label: 'Note',
            child: TextFormField(
              key: const Key('transaction-note'),
              controller: _note,
              decoration: const InputDecoration(hintText: 'Enter note'),
              onChanged: (v) => _update(draft.copyWith(note: v)),
            ),
          ),
          const SizedBox(height: 8),
          ExpansionTile(
            key: const Key('optional-details'),
            initiallyExpanded: _optionalOpen,
            tilePadding: EdgeInsets.zero,
            title: const Text('Optional Details'),
            onExpansionChanged: (v) => _optionalOpen = v,
            children: [
              TextFormField(
                controller: _location,
                decoration: InputDecoration(
                  labelText: 'Location',
                  errorText: _first(fieldErrors, 'location'),
                ),
                onChanged: (v) => _update(draft.copyWith(location: v)),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _image,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: 'Image URL',
                  errorText: _first(fieldErrors, 'image'),
                ),
                onChanged: (v) => _update(draft.copyWith(image: v)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FinMateActionButton(
            label: editing
                ? 'Save Changes'
                : 'Save ${draft.type.name[0].toUpperCase()}${draft.type.name.substring(1)}',
            loading: mutation.isSubmitting,
            onPressed: mutation.isSubmitting
                ? null
                : () => _submit(context, draft),
          ),
        ],
      ),
    );
  }

  void _update(TransactionDraft draft) =>
      ref.read(transactionMutationProvider.notifier).updateDraft(draft);
  Future<void> _submit(BuildContext context, TransactionDraft draft) async {
    if (!_formKey.currentState!.validate()) return;
    if (draft.accountId == null ||
        draft.date == null ||
        (draft.type == TransactionType.transfer
            ? draft.destinationAccountId == null ||
                  draft.destinationAccountId == draft.accountId
            : draft.categoryId == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complete all required fields.')),
      );
      return;
    }
    final controller = ref.read(transactionMutationProvider.notifier);
    final result = widget.transaction == null
        ? await controller.create()
        : await controller.edit(widget.transaction!);
    if (result == null || !context.mounted) return;
    if (result.warnings.isNotEmpty) {
      await _showWarnings(context, result.warnings);
    }
    if (!context.mounted) return;
    if (widget.transaction == null) {
      context.go('/transactions');
    } else {
      context.pop();
    }
  }

  void _returnFromForm(BuildContext context) {
    if (context.canPop()) {
      context.pop();
      return;
    }
    final transaction = widget.transaction;
    context.go(
      transaction == null ? '/transactions' : '/transactions/${transaction.id}',
    );
  }

  Future<void> _showWarnings(
    BuildContext context,
    List<ReservationWarning> warnings,
  ) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Reservation Shortfall Warning'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'The transaction succeeded, but available balance is below funds reserved for saving goals.',
            ),
            const SizedBox(height: 12),
            for (final warning in warnings)
              ListTile(
                title: Text('Account #${warning.accountId}'),
                subtitle: Text(
                  'Current ${FinMateFormatters.money(warning.currentBalance)}\nReserved ${FinMateFormatters.money(warning.reservedBalance)}\nAvailable ${FinMateFormatters.money(warning.availableBalance)}',
                ),
              ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    ),
  );
}

class EditTransactionScreen extends ConsumerWidget {
  const EditTransactionScreen({required this.transactionId, super.key});
  final int transactionId;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(transactionDetailProvider(transactionId))
      .when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (_, _) => Scaffold(
          body: TransactionStatePanel(
            title: 'Unable to Edit',
            message: 'The transaction could not be loaded.',
            onRetry: () =>
                ref.invalidate(transactionDetailProvider(transactionId)),
          ),
        ),
        data: (value) => value.isCancelled
            ? const Scaffold(
                body: TransactionStatePanel(
                  title: 'Transaction Is Cancelled',
                  message: 'Cancelled transactions cannot be edited.',
                ),
              )
            : TransactionFormScreen(transaction: value),
      );
}

String? _first(Map<String, List<String>> errors, String key) {
  final values = errors[key];
  return values == null || values.isEmpty ? null : values.first;
}

bool _zero(String value) => RegExp(r'^0+(?:\.0+)?$').hasMatch(value.trim());
