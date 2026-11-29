import 'saving_goal.dart';

class SavingGoalPagination {
  const SavingGoalPagination({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
  });
  final int currentPage, perPage, total, lastPage;
  bool get hasMore => currentPage < lastPage;
  factory SavingGoalPagination.fromJson(Map<String, dynamic> json) =>
      SavingGoalPagination(
        currentPage: goalInt(json, 'current_page'),
        perPage: goalInt(json, 'per_page'),
        total: goalInt(json, 'total'),
        lastPage: goalInt(json, 'last_page'),
      );
}

class SavingGoalPage {
  const SavingGoalPage({required this.items, required this.pagination});
  final List<SavingGoal> items;
  final SavingGoalPagination pagination;
  factory SavingGoalPage.fromJson(Map<String, dynamic> json) {
    final goals = json['goals'];
    final pagination = json['pagination'];
    if (goals is! List || pagination is! Map) {
      throw const FormatException('Invalid saving goals list envelope');
    }
    return SavingGoalPage(
      items: goals
          .map((item) {
            if (item is! Map) {
              throw const FormatException('Invalid saving goal item');
            }
            return SavingGoal.fromJson(Map<String, dynamic>.from(item));
          })
          .toList(growable: false),
      pagination: SavingGoalPagination.fromJson(
        Map<String, dynamic>.from(pagination),
      ),
    );
  }
}
