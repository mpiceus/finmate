enum TransactionType {
  income('INCOME'),
  expense('EXPENSE'),
  transfer('TRANSFER');

  const TransactionType(this.wireValue);
  final String wireValue;

  static TransactionType parse(Object? value) => values.firstWhere(
    (item) => item.wireValue == value,
    orElse: () => throw FormatException('Unknown transaction type: $value'),
  );
}

enum TransactionStatus {
  completed('COMPLETED'),
  cancelled('CANCELLED');

  const TransactionStatus(this.wireValue);
  final String wireValue;

  static TransactionStatus parse(Object? value) => values.firstWhere(
    (item) => item.wireValue == value,
    orElse: () => throw FormatException('Unknown transaction status: $value'),
  );
}

class Transaction {
  const Transaction({
    required this.id,
    required this.accountId,
    required this.type,
    required this.amount,
    required this.date,
    required this.status,
    this.categoryId,
    this.note,
    this.location,
    this.image,
    this.destinationAccountId,
    this.recurringOccurrenceId,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    final date = DateTime.tryParse(json['transaction_date']?.toString() ?? '');
    final amount = json['amount']?.toString();
    if (date == null ||
        amount == null ||
        !RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(amount)) {
      throw const FormatException('Invalid transaction money or date');
    }
    return Transaction(
      id: _requiredInt(json, 'transaction_id'),
      accountId: _requiredInt(json, 'account_id'),
      categoryId: _nullableInt(json['category_id'], 'category_id'),
      type: TransactionType.parse(json['transaction_type']),
      amount: amount,
      date: date.toUtc(),
      note: _nullableString(json['note']),
      location: _nullableString(json['location']),
      image: _nullableString(json['image']),
      destinationAccountId: _nullableInt(
        json['destination_account_id'],
        'destination_account_id',
      ),
      recurringOccurrenceId: _nullableInt(
        json['recurring_occurrence_id'],
        'recurring_occurrence_id',
      ),
      status: TransactionStatus.parse(json['status']),
    );
  }

  final int id;
  final int accountId;
  final int? categoryId;
  final TransactionType type;
  final String amount;
  final DateTime date;
  final String? note;
  final String? location;
  final String? image;
  final int? destinationAccountId;
  final int? recurringOccurrenceId;
  final TransactionStatus status;

  bool get isCancelled => status == TransactionStatus.cancelled;
  bool get isFuture => date.isAfter(DateTime.now().toUtc());
}

class ReservationWarning {
  const ReservationWarning({
    required this.accountId,
    required this.currentBalance,
    required this.reservedBalance,
    required this.availableBalance,
    required this.reservationShortfall,
  });

  factory ReservationWarning.fromJson(Map<String, dynamic> json) =>
      ReservationWarning(
        accountId: _requiredInt(json, 'account_id'),
        currentBalance: _money(json, 'current_balance'),
        reservedBalance: _money(json, 'reserved_balance'),
        availableBalance: _money(json, 'available_balance', signed: true),
        reservationShortfall: _money(json, 'reservation_shortfall'),
      );

  final int accountId;
  final String currentBalance;
  final String reservedBalance;
  final String availableBalance;
  final String reservationShortfall;
}

class TransactionMutationResult {
  const TransactionMutationResult({
    required this.transaction,
    this.warnings = const [],
  });
  final Transaction transaction;
  final List<ReservationWarning> warnings;
}

int _requiredInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is int) return value;
  final parsed = int.tryParse(value?.toString() ?? '');
  if (parsed == null) throw FormatException('Invalid $key');
  return parsed;
}

int? _nullableInt(Object? value, String key) {
  if (value == null) return null;
  if (value is int) return value;
  final parsed = int.tryParse(value.toString());
  if (parsed == null) throw FormatException('Invalid $key');
  return parsed;
}

String? _nullableString(Object? value) {
  if (value == null) return null;
  if (value is! String) throw const FormatException('Invalid string field');
  return value;
}

String _money(Map<String, dynamic> json, String key, {bool signed = false}) {
  final value = json[key]?.toString();
  final pattern = signed ? r'^-?\d+(?:\.\d{1,2})?$' : r'^\d+(?:\.\d{1,2})?$';
  if (value == null || !RegExp(pattern).hasMatch(value)) {
    throw FormatException('Invalid $key');
  }
  return value;
}
