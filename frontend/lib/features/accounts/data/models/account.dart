enum AccountType {
  cash('CASH'),
  regular('REGULAR'),
  savings('SAVINGS');

  const AccountType(this.wireValue);
  final String wireValue;

  static AccountType fromJson(Object? value) => values.firstWhere(
    (item) => item.wireValue == value,
    orElse: () => throw FormatException('Unknown account type: $value'),
  );
}

enum AccountStatus {
  active('ACTIVE'),
  inactive('INACTIVE');

  const AccountStatus(this.wireValue);
  final String wireValue;

  static AccountStatus fromJson(Object? value) => values.firstWhere(
    (item) => item.wireValue == value,
    orElse: () => throw FormatException('Unknown account status: $value'),
  );
}

class Account {
  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.initialBalance,
    required this.currentBalance,
    required this.status,
    this.bankName,
    this.bankAccountNumber,
    this.createdAt,
  });

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    id: _requiredInt(json, 'account_id'),
    name: _requiredString(json, 'account_name'),
    type: AccountType.fromJson(json['account_type']),
    bankName: _nullableString(json['bank_name']),
    bankAccountNumber: _nullableString(json['bank_account_number']),
    initialBalance: _requiredMoney(json, 'initial_balance'),
    currentBalance: _requiredMoney(json, 'current_balance'),
    status: AccountStatus.fromJson(json['status']),
    createdAt: json['created_at'] == null
        ? null
        : DateTime.tryParse(json['created_at'].toString()),
  );

  final int id;
  final String name;
  final AccountType type;
  final String? bankName;
  final String? bankAccountNumber;
  final String initialBalance;
  final String currentBalance;
  final AccountStatus status;
  final DateTime? createdAt;

  bool get isCash => type == AccountType.cash;
  bool get isActive => status == AccountStatus.active;
}

int _requiredInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is int) return value;
  final parsed = int.tryParse(value?.toString() ?? '');
  if (parsed == null) throw FormatException('Invalid $key');
  return parsed;
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) throw FormatException('Invalid $key');
  return value;
}

String _requiredMoney(Map<String, dynamic> json, String key) {
  final value = json[key]?.toString();
  if (value == null || !RegExp(r'^-?\d+(?:\.\d+)?$').hasMatch(value)) {
    throw FormatException('Invalid $key');
  }
  return value;
}

String? _nullableString(Object? value) => value?.toString();
