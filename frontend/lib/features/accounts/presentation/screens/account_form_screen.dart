import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../data/models/account.dart';
import '../providers/accounts_controller.dart';
import '../widgets/account_widgets.dart';

class AccountFormScreen extends ConsumerStatefulWidget {
  const AccountFormScreen({this.account, super.key});
  final Account? account;
  @override
  ConsumerState<AccountFormScreen> createState() => _AccountFormScreenState();
}

class EditAccountScreen extends ConsumerWidget {
  const EditAccountScreen({required this.accountId, super.key});
  final int accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(accountDetailProvider(accountId))
      .when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (error, _) => Scaffold(
          backgroundColor: FinMateColors.babyBlue,
          body: Column(
            children: [
              const AccountsHeader(title: 'Edit Account'),
              Expanded(
                child: FinMateContentSurface(
                  child: AccountsMessage(
                    title: 'Couldn’t load account',
                    message: error is ApiException
                        ? error.message
                        : 'Please try again.',
                    onAction: () =>
                        ref.invalidate(accountDetailProvider(accountId)),
                  ),
                ),
              ),
            ],
          ),
        ),
        data: (account) => AccountFormScreen(account: account),
      );
}

class _AccountFormScreenState extends ConsumerState<AccountFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _bank;
  late final TextEditingController _number;
  late final TextEditingController _initial;
  late AccountType _type;

  @override
  void initState() {
    super.initState();
    final draft = widget.account == null
        ? const AccountDraft()
        : AccountDraft.fromAccount(widget.account!);
    _name = TextEditingController(text: draft.name);
    _bank = TextEditingController(text: draft.bankName);
    _number = TextEditingController(text: draft.bankAccountNumber);
    _initial = TextEditingController(text: draft.initialBalance);
    _type = draft.type;
    Future.microtask(() {
      if (widget.account == null) {
        ref.read(accountMutationProvider.notifier).startCreate();
      } else {
        ref.read(accountMutationProvider.notifier).startEdit(widget.account!);
      }
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _bank.dispose();
    _number.dispose();
    _initial.dispose();
    super.dispose();
  }

  AccountDraft get _draft => AccountDraft(
    name: _name.text,
    type: _type,
    bankName: _bank.text,
    bankAccountNumber: _number.text,
    initialBalance: _initial.text,
  );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    ref.read(accountMutationProvider.notifier).updateDraft(_draft);
    final result = widget.account == null
        ? await ref.read(accountMutationProvider.notifier).create()
        : await ref
              .read(accountMutationProvider.notifier)
              .edit(widget.account!);
    if (!mounted) return;
    if (result != null) {
      context.go('/accounts/${result.id}');
      return;
    }
    final state = ref.read(accountMutationProvider);
    final message = state.isOutcomeUnknown
        ? 'The result is not confirmed. Your form is preserved. Check the Accounts list before deciding to submit again.'
        : state.error is ApiException
        ? (state.error as ApiException).message
        : 'Could not save the account.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 6)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mutation = ref.watch(accountMutationProvider);
    final errors = mutation.validationErrors;
    final isCreate = widget.account == null;
    final isCashEdit = widget.account?.isCash ?? false;
    return Scaffold(
      backgroundColor: FinMateColors.babyBlue,
      body: Column(
        children: [
          AccountsHeader(
            title: widget.account == null ? 'Add Account' : 'Edit Account',
          ),
          Expanded(
            child: FinMateContentSurface(
              child: Form(
                key: _formKey,
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(36, 36, 36, 40),
                  children: [
                    if (!isCreate) ...[
                      AccountsFormField(
                        label: 'Account Name',
                        controller: _name,
                        errorText: errors['account_name']?.firstOrNull,
                        validator: _required,
                      ),
                      const SizedBox(height: 18),
                    ],
                    const Text(
                      'Account Type',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 7),
                    if (isCreate)
                      DropdownButtonFormField<AccountType>(
                        key: const Key('account-type-dropdown'),
                        initialValue: _type,
                        items: const [
                          DropdownMenuItem(
                            value: AccountType.regular,
                            child: Text('Regular Bank Account'),
                          ),
                          DropdownMenuItem(
                            value: AccountType.savings,
                            child: Text('Savings Account'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _type = value);
                        },
                      )
                    else
                      _ReadOnlyAccountType(type: _type),
                    const SizedBox(height: 18),
                    if (isCreate) ...[
                      AccountsFormField(
                        label: 'Account Name',
                        controller: _name,
                        errorText: errors['account_name']?.firstOrNull,
                        validator: _required,
                      ),
                      const SizedBox(height: 18),
                    ],
                    if (!isCashEdit) ...[
                      AccountsFormField(
                        label: 'Bank Name',
                        controller: _bank,
                        errorText: errors['bank_name']?.firstOrNull,
                        validator: _required,
                      ),
                      const SizedBox(height: 18),
                      AccountsFormField(
                        label: 'Account Number',
                        controller: _number,
                        errorText: errors['bank_account_number']?.firstOrNull,
                        validator: _required,
                      ),
                      const SizedBox(height: 18),
                    ],
                    AccountsFormField(
                      label: 'Initial Balance',
                      controller: _initial,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      errorText: errors['initial_balance']?.firstOrNull,
                      validator: _money,
                    ),
                    const SizedBox(height: 9),
                    const Text(
                      'Initial balance may be locked after this account is used in a transaction.',
                      style: TextStyle(
                        fontSize: 11,
                        color: FinMateColors.textMuted,
                      ),
                    ),
                    if (mutation.error is ConflictApiException) ...[
                      const SizedBox(height: 12),
                      Text(
                        (mutation.error as ConflictApiException).message,
                        style: const TextStyle(
                          color: FinMateColors.error,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 30),
                    Center(
                      child: FinMateActionButton(
                        label: widget.account == null
                            ? 'Add Account'
                            : 'Save Changes',
                        loading: mutation.isSubmitting,
                        onPressed: _submit,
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

class _ReadOnlyAccountType extends StatelessWidget {
  const _ReadOnlyAccountType({required this.type});

  final AccountType type;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Account Type',
    value: '${type.wireValue}, read only',
    readOnly: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          key: const Key('account-type-read-only'),
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: FinMateColors.lighterBlue,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: FinMateColors.babyBlue),
          ),
          child: Text(
            type.wireValue,
            style: const TextStyle(
              fontFamily: 'League Spartan',
              fontSize: 14,
              color: FinMateColors.textMuted,
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Cannot be changed.',
          style: TextStyle(
            fontFamily: 'League Spartan',
            fontSize: 14,
            color: FinMateColors.textMuted,
          ),
        ),
      ],
    ),
  );
}

String? _required(String? value) =>
    value == null || value.trim().isEmpty ? 'This field is required.' : null;

String? _money(String? value) {
  final text = value?.trim() ?? '';
  if (!RegExp(r'^\d{1,13}(?:\.\d{1,2})?$').hasMatch(text)) {
    return 'Enter a non-negative amount with up to 2 decimals.';
  }
  final parts = text.split('.');
  final whole = BigInt.parse(parts.first);
  if (whole > BigInt.parse('9999999999999')) return 'Amount is too large.';
  if (whole == BigInt.parse('9999999999999') &&
      parts.length > 1 &&
      int.parse(parts[1].padRight(2, '0')) > 99) {
    return 'Amount is too large.';
  }
  return null;
}
