import 'transaction.dart';

class TransactionFilter {
  const TransactionFilter({
    this.type,
    this.status,
    this.accountId,
    this.categoryId,
    this.dateFrom,
    this.dateTo,
    this.sort = 'transaction_date',
    this.direction = 'desc',
  });
  final TransactionType? type;
  final TransactionStatus? status;
  final int? accountId;
  final int? categoryId;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final String sort;
  final String direction;

  Map<String, dynamic> query({required int page, int perPage = 15}) => {
    if (type != null) 'type': type!.wireValue,
    if (status != null) 'status': status!.wireValue,
    if (accountId != null) 'account_id': accountId,
    if (categoryId != null) 'category_id': categoryId,
    if (dateFrom != null)
      'date_from': BusinessDate.startUtc(dateFrom!).toIso8601String(),
    if (dateTo != null)
      'date_to': BusinessDate.endUtc(dateTo!).toIso8601String(),
    'sort': sort,
    'direction': direction,
    'page': page,
    'per_page': perPage,
  };

  TransactionFilter copyWith({
    TransactionType? type,
    TransactionStatus? status,
    int? accountId,
    int? categoryId,
    DateTime? dateFrom,
    DateTime? dateTo,
    String? sort,
    String? direction,
    bool clearType = false,
    bool clearStatus = false,
    bool clearAccount = false,
    bool clearCategory = false,
    bool clearDateFrom = false,
    bool clearDateTo = false,
  }) => TransactionFilter(
    type: clearType ? null : type ?? this.type,
    status: clearStatus ? null : status ?? this.status,
    accountId: clearAccount ? null : accountId ?? this.accountId,
    categoryId: clearCategory ? null : categoryId ?? this.categoryId,
    dateFrom: clearDateFrom ? null : dateFrom ?? this.dateFrom,
    dateTo: clearDateTo ? null : dateTo ?? this.dateTo,
    sort: sort ?? this.sort,
    direction: direction ?? this.direction,
  );
}

abstract final class BusinessDate {
  static const _offset = Duration(hours: 7);
  static DateTime startUtc(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day).subtract(_offset);
  static DateTime endUtc(DateTime date) => DateTime.utc(
    date.year,
    date.month,
    date.day + 1,
  ).subtract(_offset).subtract(const Duration(microseconds: 1));
  static DateTime displayDate(DateTime utc) => utc.toUtc().add(_offset);
  static String serialize(DateTime date) => startUtc(date).toIso8601String();
}
