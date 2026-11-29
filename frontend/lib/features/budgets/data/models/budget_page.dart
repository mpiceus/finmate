import 'budget.dart';

class BudgetPagination {
  const BudgetPagination({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
  });
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;
  bool get hasMore => currentPage < lastPage;
  factory BudgetPagination.fromJson(Map<String, dynamic> json) =>
      BudgetPagination(
        currentPage: json['current_page'] as int,
        perPage: json['per_page'] as int,
        total: json['total'] as int,
        lastPage: json['last_page'] as int,
      );
}

class BudgetPage {
  const BudgetPage({required this.items, required this.pagination});
  final List<Budget> items;
  final BudgetPagination pagination;
  factory BudgetPage.fromJson(Map<String, dynamic> json) {
    final rawItems = json['budgets'];
    final rawPagination = json['pagination'];
    if (rawItems is! List || rawPagination is! Map) {
      throw const FormatException('Invalid budget list envelope');
    }
    return BudgetPage(
      items: rawItems
          .map((item) {
            if (item is! Map) {
              throw const FormatException('Invalid budget item');
            }
            return Budget.fromJson(Map<String, dynamic>.from(item));
          })
          .toList(growable: false),
      pagination: BudgetPagination.fromJson(
        Map<String, dynamic>.from(rawPagination),
      ),
    );
  }
}
