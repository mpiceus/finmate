class AccountSummary {
  const AccountSummary({
    required this.totalBalance,
    required this.activeTotalBalance,
    required this.allTotalBalance,
    required this.cashBalance,
    required this.bankBalance,
    required this.accountsCount,
    required this.allAccountsCount,
  });

  factory AccountSummary.fromJson(Map<String, dynamic> json) => AccountSummary(
    totalBalance: _money(json, 'total_balance'),
    activeTotalBalance: _money(json, 'active_total_balance'),
    allTotalBalance: _money(json, 'all_total_balance'),
    cashBalance: _money(json, 'cash_balance'),
    bankBalance: _money(json, 'bank_balance'),
    accountsCount: _integer(json, 'accounts_count'),
    allAccountsCount: _integer(json, 'all_accounts_count'),
  );

  final String totalBalance;
  final String activeTotalBalance;
  final String allTotalBalance;
  final String cashBalance;
  final String bankBalance;
  final int accountsCount;
  final int allAccountsCount;
}

String _money(Map<String, dynamic> json, String key) {
  final value = json[key]?.toString();
  if (value == null || !RegExp(r'^-?\d+(?:\.\d+)?$').hasMatch(value)) {
    throw FormatException('Invalid $key');
  }
  return value;
}

int _integer(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is int) return value;
  final parsed = int.tryParse(value?.toString() ?? '');
  if (parsed == null) throw FormatException('Invalid $key');
  return parsed;
}
