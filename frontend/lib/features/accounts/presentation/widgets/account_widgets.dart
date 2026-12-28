import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../data/accounts_repository.dart';
import '../../data/models/account.dart';
import '../../data/models/account_summary.dart';

class AccountsHeader extends StatelessWidget {
  const AccountsHeader({
    required this.title,
    this.showNotification = false,
    this.onBack,
    super.key,
  });
  final String title;
  final bool showNotification;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 112,
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              child: IconButton(
                tooltip: 'Back',
                onPressed:
                    onBack ??
                    (Navigator.of(context).canPop()
                        ? () => Navigator.of(context).pop()
                        : null),
                icon: SvgPicture.asset(
                  'assets/images/accounts_figma_1.svg',
                  width: 22,
                  colorFilter: const ColorFilter.mode(
                    FinMateColors.textPrimary,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: FinMateColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(
              width: 44,
              child: showNotification
                  ? DecoratedBox(
                      decoration: const BoxDecoration(
                        color: FinMateColors.lighterBlue,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(11),
                        child: SvgPicture.asset(
                          'assets/images/accounts_figma_4.svg',
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    ),
  );
}

class AccountSummaryCard extends StatelessWidget {
  const AccountSummaryCard({required this.summary, super.key});
  final AccountSummary summary;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 17, 20, 16),
    decoration: BoxDecoration(
      color: const Color(0xFF154AAF),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'TOTAL BALANCE',
          style: TextStyle(color: Colors.white, fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          FinMateFormatters.money(summary.activeTotalBalance),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Wrap(
          spacing: 24,
          runSpacing: 4,
          children: [
            Text(
              'Cash  ${FinMateFormatters.money(summary.cashBalance)}',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
            Text(
              'Bank  ${FinMateFormatters.money(summary.bankBalance)}',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
      ],
    ),
  );
}

class AccountsFilterBar extends StatelessWidget {
  const AccountsFilterBar({
    required this.value,
    required this.onChanged,
    super.key,
  });
  final AccountsFilter value;
  final ValueChanged<AccountsFilter> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 2,
    runSpacing: 4,
    children: AccountsFilter.values
        .map((filter) {
          final selected = filter == value;
          final label = switch (filter) {
            AccountsFilter.all => 'All',
            AccountsFilter.active => 'Active',
            AccountsFilter.inactive => 'Inactive',
          };
          return ChoiceChip(
            label: Text(label),
            selected: selected,
            onSelected: (_) => onChanged(filter),
            selectedColor: FinMateColors.babyBlue,
            backgroundColor: FinMateColors.lighterBlue,
            side: BorderSide(
              color: selected ? FinMateColors.primaryBlue : Colors.transparent,
            ),
            visualDensity: VisualDensity.compact,
          );
        })
        .toList(growable: false),
  );
}

class AccountCard extends StatelessWidget {
  const AccountCard({required this.account, required this.onTap, super.key});
  final Account account;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final details = account.isCash
        ? 'CASH · System account'
        : '${account.type.wireValue} · ${account.bankName ?? ''}${account.bankAccountNumber == null ? '' : ' ···· ${_lastFour(account.bankAccountNumber!)}'}';
    return Material(
      color: FinMateColors.lighterBlue,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: FinMateColors.babyBlue),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      account.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (!account.isActive) const AccountStatusChip(),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                details,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: FinMateColors.textMuted,
                  fontSize: 12,
                ),
              ),
              const Divider(color: FinMateColors.babyBlue),
              Text(
                FinMateFormatters.money(account.currentBalance),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AccountStatusChip extends StatelessWidget {
  const AccountStatusChip({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: FinMateColors.warning,
      borderRadius: BorderRadius.circular(20),
    ),
    child: const Text(
      'Inactive',
      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
    ),
  );
}

class AccountsSkeleton extends StatelessWidget {
  const AccountsSkeleton({super.key});
  @override
  Widget build(BuildContext context) => Column(
    children: List.generate(
      4,
      (index) => Container(
        height: index == 0 ? 104 : 122,
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: FinMateColors.lighterBlue,
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    ),
  );
}

class AccountsMessage extends StatelessWidget {
  const AccountsMessage({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 44),
    child: Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: FinMateColors.textMuted),
        ),
        if (onAction != null) ...[
          const SizedBox(height: 20),
          FinMateActionButton(
            label: actionLabel ?? 'Retry',
            onPressed: onAction,
          ),
        ],
      ],
    ),
  );
}

class FinMateActionButton extends StatelessWidget {
  const FinMateActionButton({
    required this.label,
    required this.onPressed,
    this.destructive = false,
    this.loading = false,
    super.key,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool destructive;
  final bool loading;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 207,
    height: 45,
    child: FilledButton(
      onPressed: loading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: destructive
            ? FinMateColors.warning
            : FinMateColors.babyBlue,
      ),
      child: loading
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
    ),
  );
}

class AccountsFormField extends StatelessWidget {
  const AccountsFormField({
    required this.label,
    required this.controller,
    this.errorText,
    this.keyboardType,
    this.enabled = true,
    this.validator,
    super.key,
  });
  final String label;
  final TextEditingController controller;
  final String? errorText;
  final TextInputType? keyboardType;
  final bool enabled;
  final String? Function(String?)? validator;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      const SizedBox(height: 7),
      TextFormField(
        controller: controller,
        enabled: enabled,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(errorText: errorText),
      ),
    ],
  );
}

String _lastFour(String value) =>
    value.length <= 4 ? value : value.substring(value.length - 4);
