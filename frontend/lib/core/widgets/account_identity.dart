import 'package:flutter/material.dart';

import '../../features/accounts/data/models/account.dart';

class AccountIdentity {
  const AccountIdentity({required this.primary, this.secondary});

  factory AccountIdentity.fromAccount(Account? account, {required int id}) {
    if (account == null) return AccountIdentity(primary: 'Account #$id');
    final name = account.name.trim();
    if (account.isCash) {
      return AccountIdentity(primary: name.isEmpty ? 'Cash' : name);
    }
    final bank = account.bankName?.trim();
    final primary = bank == null || bank.isEmpty
        ? (name.isEmpty ? 'Account #$id' : name)
        : (name.isEmpty ? bank : '$bank · $name');
    final suffix = _maskedSuffix(account.bankAccountNumber);
    final type = switch (account.type) {
      AccountType.regular => 'Regular Account',
      AccountType.savings => 'Savings Account',
      AccountType.cash => '',
    };
    return AccountIdentity(
      primary: primary,
      secondary: suffix == null ? type : '$type · $suffix',
    );
  }

  final String primary;
  final String? secondary;

  static String? _maskedSuffix(String? number) {
    final text = number?.trim() ?? '';
    if (text.isEmpty) return null;
    final suffix = text.length <= 4 ? text : text.substring(text.length - 4);
    return '••••$suffix';
  }
}

class AccountIdentityTile extends StatelessWidget {
  const AccountIdentityTile({required this.identity, this.trailing, super.key});
  final AccountIdentity identity;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final showSecondary = constraints.maxHeight >= 38;
      return Row(
        children: [
          const Icon(Icons.account_balance_wallet_outlined, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  identity.primary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (showSecondary)
                  if (identity.secondary case final secondary?)
                    Text(
                      secondary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
              ],
            ),
          ),
          trailing ?? const SizedBox.shrink(),
        ],
      );
    },
  );
}
