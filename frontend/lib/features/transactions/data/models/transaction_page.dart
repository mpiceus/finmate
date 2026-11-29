import 'transaction.dart';

class TransactionPagination {
  const TransactionPagination({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
  });
  factory TransactionPagination.fromJson(Map<String, dynamic> json) =>
      TransactionPagination(
        currentPage: _int(json['current_page'], 'current_page'),
        perPage: _int(json['per_page'], 'per_page'),
        total: _int(json['total'], 'total'),
        lastPage: _int(json['last_page'], 'last_page'),
      );
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;
  bool get hasMore => currentPage < lastPage;
}

class TransactionPage {
  const TransactionPage({required this.items, required this.pagination});
  factory TransactionPage.fromJson(Map<String, dynamic> json) {
    final items = json['transactions'];
    final pagination = json['pagination'];
    if (items is! List || pagination is! Map) {
      throw const FormatException('Invalid transactions page');
    }
    return TransactionPage(
      items: items
          .map(
            (item) =>
                Transaction.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(growable: false),
      pagination: TransactionPagination.fromJson(
        Map<String, dynamic>.from(pagination),
      ),
    );
  }
  final List<Transaction> items;
  final TransactionPagination pagination;
}

int _int(Object? value, String key) {
  if (value is int) return value;
  final parsed = int.tryParse(value?.toString() ?? '');
  if (parsed == null) throw FormatException('Invalid $key');
  return parsed;
}
