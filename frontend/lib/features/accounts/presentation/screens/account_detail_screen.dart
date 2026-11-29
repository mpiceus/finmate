import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../data/models/account.dart';
import '../providers/accounts_controller.dart';
import '../widgets/account_widgets.dart';

class AccountDetailScreen extends ConsumerWidget {
  const AccountDetailScreen({required this.accountId, super.key});
  final int accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(accountDetailProvider(accountId));
    final loadedAccount = detail.value;
    return Scaffold(
      backgroundColor: FinMateColors.babyBlue,
      body: Column(
        children: [
          AccountsHeader(
            title: loadedAccount?.isCash == true
                ? 'Cash Account'
                : 'Account Details',
          ),
          Expanded(
            child: FinMateContentSurface(
              child: detail.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => AccountsMessage(
                  title: error is ClientApiException && error.statusCode == 404
                      ? 'Account not found'
                      : 'Couldn’t load account',
                  message: error is ApiException
                      ? error.message
                      : 'Please try again.',
                  onAction: () =>
                      ref.invalidate(accountDetailProvider(accountId)),
                ),
                data: (account) => _AccountDetail(account: account),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountDetail extends ConsumerWidget {
  const _AccountDetail({required this.account});
  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListView(
    padding: const EdgeInsets.fromLTRB(23, 32, 23, 32),
    children: [
      AccountCard(account: account, onTap: null),
      if (account.isCash) ...[
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
          decoration: BoxDecoration(
            color: FinMateColors.lighterBlue,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Protected Account',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 8),
              Text(
                'Cash is created automatically. It cannot be created again, converted, or deactivated.',
                style: TextStyle(fontSize: 12, color: FinMateColors.textMuted),
              ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 17),
      _ReadOnlyField(
        label: 'Account Type',
        value: account.type.wireValue,
        helper: account.isCash ? 'Read only' : 'Cannot be changed.',
      ),
      const SizedBox(height: 17),
      _ReadOnlyField(
        label: 'Initial Balance',
        value: FinMateFormatters.money(account.initialBalance),
        helper: 'May be locked after transactions.',
      ),
      if (!account.isCash) ...[
        const SizedBox(height: 17),
        _ReadOnlyField(
          label: 'Status',
          value: account.status.wireValue,
          white: true,
        ),
      ],
      const SizedBox(height: 14),
      Center(
        child: FinMateActionButton(
          label: 'Edit Account',
          onPressed: () =>
              context.push('/accounts/${account.id}/edit', extra: account),
        ),
      ),
      if (!account.isCash) ...[
        const SizedBox(height: 12),
        Center(
          child: FinMateActionButton(
            label: account.isActive
                ? 'Deactivate Account'
                : 'Reactivate Account',
            destructive: account.isActive,
            onPressed: () => _confirmStatus(context, ref, account),
          ),
        ),
      ],
    ],
  );
}

Future<void> _confirmStatus(
  BuildContext context,
  WidgetRef ref,
  Account account,
) async {
  final target = account.isActive
      ? AccountStatus.inactive
      : AccountStatus.active;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: FinMateColors.surfaceMint,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      title: Text(
        account.isActive ? 'Deactivate Account?' : 'Reactivate Account?',
      ),
      content: Text(
        account.isActive
            ? 'The account will be hidden from the Active list. Existing financial records are not deleted.'
            : 'The account will return to the Active list.',
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(account.isActive ? 'Deactivate' : 'Reactivate'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  final result = await ref
      .read(accountMutationProvider.notifier)
      .setStatus(account, target);
  if (!context.mounted) return;
  if (result != null) {
    ref.invalidate(accountDetailProvider(account.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          target == AccountStatus.active
              ? 'Account reactivated.'
              : 'Account deactivated.',
        ),
      ),
    );
  } else {
    final mutation = ref.read(accountMutationProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          mutation.isOutcomeUnknown
              ? 'The result is unknown. Refresh account details before trying again.'
              : (mutation.error is ApiException
                    ? (mutation.error as ApiException).message
                    : 'Could not update the account.'),
        ),
      ),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({
    required this.label,
    required this.value,
    this.helper,
    this.white = false,
  });
  final String label;
  final String value;
  final String? helper;
  final bool white;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
      const SizedBox(height: 7),
      Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        decoration: BoxDecoration(
          color: white ? Colors.white : FinMateColors.lighterBlue,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: FinMateColors.babyBlue),
        ),
        child: Text(value, style: const TextStyle(fontSize: 13)),
      ),
      if (helper != null) ...[
        const SizedBox(height: 4),
        Text(
          helper!,
          style: const TextStyle(fontSize: 11, color: FinMateColors.textMuted),
        ),
      ],
    ],
  );
}
