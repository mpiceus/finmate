import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/account_identity.dart';
import '../../../accounts/data/models/account.dart';
import '../../../categories/data/models/category.dart';
import '../../../categories/presentation/widgets/category_widgets.dart';
import '../../../categories/presentation/widgets/hierarchical_category_selector.dart';
import '../../data/models/transaction.dart';
import '../../data/models/transaction_filter.dart';

class TransactionTypeBar extends StatelessWidget {
  const TransactionTypeBar({
    required this.value,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });
  final TransactionType value;
  final ValueChanged<TransactionType> onChanged;
  final bool enabled;
  @override
  Widget build(BuildContext context) => SegmentedButton<TransactionType>(
    key: const Key('transaction-type-selector'),
    style: ButtonStyle(
      side: const WidgetStatePropertyAll(BorderSide.none),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? FinMateColors.babyBlue
            : FinMateColors.lighterBlue,
      ),
      foregroundColor: const WidgetStatePropertyAll(FinMateColors.textPrimary),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    segments: const [
      ButtonSegment(value: TransactionType.expense, label: Text('Expense')),
      ButtonSegment(value: TransactionType.income, label: Text('Income')),
      ButtonSegment(value: TransactionType.transfer, label: Text('Transfer')),
    ],
    selected: {value},
    showSelectedIcon: false,
    onSelectionChanged: enabled ? (values) => onChanged(values.first) : null,
  );
}

class TransactionCard extends StatelessWidget {
  const TransactionCard({
    required this.transaction,
    required this.accountLabel,
    required this.categoryLabel,
    this.category,
    required this.onTap,
    super.key,
  });
  final Transaction transaction;
  final String accountLabel;
  final String? categoryLabel;
  final Category? category;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final expense = transaction.type == TransactionType.expense;
    final sign = expense
        ? '−'
        : transaction.type == TransactionType.income
        ? '+'
        : '↔ ';
    final color = expense ? FinMateColors.oceanBlue : const Color(0xFF087F65);
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: InkWell(
        key: Key('transaction-${transaction.id}'),
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: FinMateColors.babyBlue,
                  borderRadius: BorderRadius.circular(18),
                ),
                child:
                    category != null &&
                        transaction.type != TransactionType.transfer
                    ? CategoryIconTile(category: category!, size: 50)
                    : Icon(
                        transaction.type == TransactionType.transfer
                            ? Icons.swap_horiz
                            : expense
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        color: FinMateColors.textPrimary,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.note?.trim().isNotEmpty == true
                          ? transaction.note!
                          : transaction.type.wireValue,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        accountLabel,
                        if (categoryLabel != null) categoryLabel,
                      ].join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                    Text(
                      FinMateFormatters.date(
                        BusinessDate.displayDate(transaction.date),
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        color: FinMateColors.primaryBlue,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$sign${FinMateFormatters.money(transaction.amount).replaceFirst('₫ ', '₫')}',
                    style: TextStyle(color: color, fontWeight: FontWeight.w600),
                  ),
                  if (transaction.isCancelled)
                    const Text(
                      'CANCELLED',
                      style: TextStyle(
                        fontSize: 10,
                        color: FinMateColors.error,
                      ),
                    )
                  else if (transaction.isFuture)
                    const Text(
                      'FUTURE',
                      style: TextStyle(
                        fontSize: 10,
                        color: FinMateColors.oceanBlue,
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
}

class TransactionAccountDropdown extends StatelessWidget {
  const TransactionAccountDropdown({
    required this.label,
    required this.accounts,
    required this.value,
    required this.onChanged,
    this.excludedId,
    this.errorText,
    super.key,
  });
  final String label;
  final List<Account> accounts;
  final int? value;
  final int? excludedId;
  final ValueChanged<int?> onChanged;
  final String? errorText;
  @override
  Widget build(BuildContext context) {
    final available = accounts
        .where((a) => a.isActive && a.id != excludedId)
        .toList();
    final safe = available.any((a) => a.id == value) ? value : null;
    return _LabeledField(
      label: label,
      child: DropdownButtonFormField<int>(
        key: Key(
          'account-selector-${label.toLowerCase().replaceAll(' ', '-')}',
        ),
        initialValue: safe,
        isExpanded: true,
        itemHeight: 64,
        decoration: InputDecoration(
          hintText: 'Select an account',
          errorText: errorText,
        ),
        items: available
            .map(
              (a) => DropdownMenuItem(
                value: a.id,
                child: AccountIdentityTile(
                  identity: AccountIdentity.fromAccount(a, id: a.id),
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}

class TransactionCategoryDropdown extends StatelessWidget {
  const TransactionCategoryDropdown({
    required this.label,
    required this.categories,
    required this.value,
    required this.onChanged,
    this.errorText,
    super.key,
  });
  final String label;
  final List<Category> categories;
  final int? value;
  final ValueChanged<int?> onChanged;
  final String? errorText;
  @override
  Widget build(BuildContext context) {
    List<Category> availableTree(List<Category> items) => [
      for (final category in items)
        if (category.isActive && category.isAvailableForTransactions)
          Category(
            id: category.id,
            name: category.name,
            type: category.type,
            status: category.status,
            isAvailableForTransactions: category.isAvailableForTransactions,
            icon: category.icon,
            needType: category.needType,
            parentId: category.parentId,
            children: availableTree(category.children),
          ),
    ];
    final roots = categories.where((c) => c.parentId == null).toList();
    final available = availableTree(roots);
    return _LabeledField(
      label: label,
      child: HierarchicalCategorySelector(
        categories: available,
        value: value,
        errorText: errorText,
        onChanged: onChanged,
      ),
    );
  }
}

class TransactionLabeledField extends StatelessWidget {
  const TransactionLabeledField({
    required this.label,
    required this.child,
    super.key,
  });
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      _LabeledField(label: label, child: child);
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
      const SizedBox(height: 6),
      child,
    ],
  );
}

class TransactionStatePanel extends StatelessWidget {
  const TransactionStatePanel({
    required this.title,
    required this.message,
    this.onRetry,
    super.key,
  });
  final String title;
  final String message;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            size: 56,
            color: FinMateColors.oceanBlue,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 20),
            FilledButton(onPressed: onRetry, child: const Text('Try Again')),
          ],
        ],
      ),
    ),
  );
}
