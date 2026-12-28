import 'package:decimal/decimal.dart';

enum ScanTransactionType { income, expense, unknown }

class ScanDraft {
  const ScanDraft({
    required this.requestId,
    required this.type,
    required this.missingFields,
    required this.warnings,
    required this.requiresConfirmation,
    this.amount,
    this.currency,
    this.transactionDate,
    this.observedDate,
    this.note,
    this.categoryId,
    this.categoryName,
    this.reasonCode,
  });

  factory ScanDraft.fromEnvelope(Map<String, dynamic> response) {
    if (response['success'] != true || response['data'] is! Map) {
      throw const FormatException('Invalid scan envelope');
    }
    final data = Map<String, dynamic>.from(response['data'] as Map);
    final extracted = data['extracted'] is Map
        ? Map<String, dynamic>.from(data['extracted'] as Map)
        : <String, dynamic>{};
    final classification = data['classification'] is Map
        ? Map<String, dynamic>.from(data['classification'] as Map)
        : <String, dynamic>{};
    final rawAmount = extracted['amount'];
    String? amount;
    if (rawAmount != null) {
      if (rawAmount is! String ||
          !RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(rawAmount) ||
          Decimal.tryParse(rawAmount) == null) {
        throw const FormatException('Invalid scan amount');
      }
      amount = rawAmount;
    }
    final rawDate = extracted['transaction_date'];
    DateTime? transactionDate;
    if (rawDate != null) {
      if (rawDate is! String || !rawDate.endsWith('Z')) {
        throw const FormatException('Invalid scan timestamp');
      }
      transactionDate = DateTime.tryParse(rawDate)?.toLocal();
      if (transactionDate == null) {
        throw const FormatException('Invalid scan timestamp');
      }
    }
    final observed = extracted['observed_date'];
    if (observed != null &&
        (observed is! String ||
            !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(observed))) {
      throw const FormatException('Invalid observed date');
    }
    final rawType = classification['transaction_type'];
    final type = switch (rawType) {
      'INCOME' => ScanTransactionType.income,
      'EXPENSE' => ScanTransactionType.expense,
      null || 'UNKNOWN' => ScanTransactionType.unknown,
      _ => throw const FormatException('Invalid scan type'),
    };
    final rawCategory = classification['category_id'];
    if (rawCategory != null && (rawCategory is! int || rawCategory <= 0)) {
      throw const FormatException('Invalid scan category');
    }
    List<String> strings(Object? value) {
      if (value == null) return const [];
      if (value is! List || value.any((e) => e is! String)) {
        throw const FormatException('Invalid scan list');
      }
      return List<String>.from(value);
    }

    if (data['requires_confirmation'] != true) {
      throw const FormatException('Scan requires confirmation');
    }
    return ScanDraft(
      requestId: data['request_id'] is String
          ? data['request_id'] as String
          : null,
      amount: amount,
      currency: extracted['currency'] is String
          ? extracted['currency'] as String
          : null,
      transactionDate: transactionDate,
      observedDate: observed as String?,
      note: extracted['note'] is String ? extracted['note'] as String : null,
      type: type,
      categoryId: rawCategory as int?,
      categoryName: classification['category_name'] is String
          ? classification['category_name'] as String
          : null,
      reasonCode: classification['reason_code'] is String
          ? classification['reason_code'] as String
          : null,
      missingFields: strings(data['missing_fields']),
      warnings: strings(data['warnings']),
      requiresConfirmation: true,
    );
  }

  final String? requestId;
  final String? amount;
  final String? currency;
  final DateTime? transactionDate;
  final String? observedDate;
  final String? note;
  final ScanTransactionType type;
  final int? categoryId;
  final String? categoryName;
  final String? reasonCode;
  final List<String> missingFields;
  final List<String> warnings;
  final bool requiresConfirmation;
}
