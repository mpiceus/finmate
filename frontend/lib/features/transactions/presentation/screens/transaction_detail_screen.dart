import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../../accounts/presentation/widgets/account_widgets.dart';
import '../../data/models/transaction.dart';
import '../../data/models/transaction_filter.dart';
import '../providers/transactions_controller.dart';
import '../widgets/transaction_widgets.dart';

class TransactionDetailScreen extends ConsumerWidget {
  const TransactionDetailScreen({required this.transactionId, super.key});
  final int transactionId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(transactionDetailProvider(transactionId));
    return Scaffold(
      backgroundColor: FinMateColors.babyBlue,
      body: Column(
        children: [
          AccountsHeader(
            title: 'Transaction Details',
            onBack: () => _returnToTransactions(context),
          ),
          Expanded(
            child: FinMateContentSurface(
              child: detail.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => TransactionStatePanel(
                  title: error is ClientApiException && error.statusCode == 404
                      ? 'Transaction Not Found'
                      : 'Couldn’t Load Transaction',
                  message:
                      error is ClientApiException && error.statusCode == 404
                      ? 'This transaction is unavailable.'
                      : 'Check your connection and try again.',
                  onRetry: () =>
                      ref.invalidate(transactionDetailProvider(transactionId)),
                ),
                data: (value) => _Detail(value: value),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void _returnToTransactions(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/transactions');
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.value});
  final Transaction value;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lookups = ref.watch(transactionLookupsProvider).asData?.value;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(23, 24, 23, 40),
      child: Column(
        children: [
          if (value.isFuture && !value.isCancelled)
            _Notice(
              title: 'Future-Dated · One-Time Transaction',
              message: 'This is not a recurring schedule. It will not affect current balance until its transaction date.',
            ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: FinMateColors.lighterBlue,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value.note?.trim().isNotEmpty == true
                      ? value.note!
                      : value.type.wireValue,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${value.type.wireValue} · ${value.status.wireValue}',
                  style: const TextStyle(fontSize: 12),
                ),
                const Divider(color: FinMateColors.babyBlue),
                Text(
                  FinMateFormatters.money(value.amount),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: FinMateColors.babyBlue),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                _Row(
                  'Source account',
                  lookups?.accountName(value.accountId) ??
                      'Account #${value.accountId}',
                ),
                if (value.destinationAccountId != null)
                  _Row(
                    'Destination account',
                    lookups?.accountName(value.destinationAccountId!) ??
                        'Account #${value.destinationAccountId}',
                  ),
                if (value.categoryId != null)
                  _Row(
                    'Category',
                    lookups?.categoryName(value.categoryId!) ??
                        'Category #${value.categoryId}',
                  ),
                _Row(
                  'Transaction date',
                  FinMateFormatters.date(BusinessDate.displayDate(value.date)),
                ),
                if (value.location?.isNotEmpty == true)
                  _Row('Location', value.location!),
                if (value.image?.isNotEmpty == true)
                  _Row('Image', value.image!),
                _Row('Transaction ID', '#${value.id}'),
                if (value.recurringOccurrenceId != null)
                  _Row(
                    'Recurring occurrence',
                    '#${value.recurringOccurrenceId}',
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (!value.isCancelled) ...[
            FinMateActionButton(
              label: 'Edit Transaction',
              onPressed: () => context.push('/transactions/${value.id}/edit'),
            ),
            const SizedBox(height: 8),
            FinMateActionButton(
              label: 'Cancel Transaction',
              onPressed: () => _confirmCancel(context, ref),
            ),
          ],
          if (value.recurringOccurrenceId != null) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => context.push(
                '/recurring/occurrences/${value.recurringOccurrenceId}',
              ),
              child: const Text('View Recurring Occurrence'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel This Transaction?'),
        content: const Text(
          'The transaction remains in history with status CANCELLED. Balance will be recalculated and cancellation may be rejected if it makes a later balance negative.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep Transaction'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel Transaction'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final success = await ref
        .read(transactionMutationProvider.notifier)
        .cancel(value);
    if (!context.mounted) return;
    final mutation = ref.read(transactionMutationProvider);
    if (success) {
      ref.invalidate(transactionDetailProvider(value.id));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Transaction cancelled.')));
    } else {
      final message = mutation.isOutcomeUnknown
          ? 'The result is not confirmed. Refresh before trying again.'
          : (mutation.error as ApiException?)?.message ??
                'Transaction was not cancelled.';
      showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Couldn’t Cancel Transaction'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Keep Transaction'),
            ),
          ],
        ),
      );
    }
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 12))),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ],
    ),
  );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.title, required this.message});
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF3CD),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text(message, style: const TextStyle(fontSize: 13)),
      ],
    ),
  );
}
