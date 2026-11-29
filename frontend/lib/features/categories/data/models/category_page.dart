import 'category.dart';

class CategoryPagination {
  const CategoryPagination({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
  });

  factory CategoryPagination.fromJson(Map<String, dynamic> json) {
    final values = [
      json['current_page'],
      json['per_page'],
      json['total'],
      json['last_page'],
    ];
    if (values.any((value) => value is! int)) {
      throw const FormatException('Invalid category pagination');
    }
    return CategoryPagination(
      currentPage: values[0]! as int,
      perPage: values[1]! as int,
      total: values[2]! as int,
      lastPage: values[3]! as int,
    );
  }

  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;
  bool get hasMore => currentPage < lastPage;
}

class CategoryPage {
  const CategoryPage({required this.categories, required this.pagination});

  factory CategoryPage.fromJson(Map<String, dynamic> json) {
    final categories = json['categories'];
    final pagination = json['pagination'];
    if (categories is! List || pagination is! Map) {
      throw const FormatException('Invalid category page response');
    }
    return CategoryPage(
      categories: categories
          .map(
            (item) => Category.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(growable: false),
      pagination: CategoryPagination.fromJson(
        Map<String, dynamic>.from(pagination),
      ),
    );
  }

  final List<Category> categories;
  final CategoryPagination pagination;
}
