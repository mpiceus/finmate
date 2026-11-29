enum CategoryType {
  income('INCOME'),
  expense('EXPENSE');

  const CategoryType(this.wireValue);
  final String wireValue;

  static CategoryType parse(Object? value) => switch (value) {
    'INCOME' => income,
    'EXPENSE' => expense,
    _ => throw FormatException('Unknown category type: $value'),
  };
}

enum CategoryStatus {
  active('ACTIVE'),
  inactive('INACTIVE');

  const CategoryStatus(this.wireValue);
  final String wireValue;

  static CategoryStatus parse(Object? value) => switch (value) {
    'ACTIVE' => active,
    'INACTIVE' => inactive,
    _ => throw FormatException('Unknown category status: $value'),
  };
}

enum CategoryNeedType {
  required('REQUIRED'),
  essential('ESSENTIAL'),
  want('WANT');

  const CategoryNeedType(this.wireValue);
  final String wireValue;

  static CategoryNeedType? parseNullable(Object? value) => switch (value) {
    null => null,
    'REQUIRED' => required,
    'ESSENTIAL' => essential,
    'WANT' => want,
    _ => throw FormatException('Unknown category need type: $value'),
  };
}

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.isAvailableForTransactions,
    this.icon,
    this.needType,
    this.parentId,
    this.children = const [],
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    final id = json['category_id'];
    final name = json['category_name'];
    final available = json['is_available_for_transactions'];
    if (id is! int || name is! String || available is! bool) {
      throw const FormatException('Invalid category response data');
    }
    final icon = json['icon'];
    final parentId = json['parent_category_id'];
    if (icon != null && icon is! String) {
      throw const FormatException('Invalid category icon');
    }
    if (parentId != null && parentId is! int) {
      throw const FormatException('Invalid category parent');
    }
    final rawChildren = json['children'];
    if (rawChildren != null && rawChildren is! List) {
      throw const FormatException('Invalid category children');
    }
    return Category(
      id: id,
      name: name,
      type: CategoryType.parse(json['category_type']),
      icon: icon as String?,
      needType: CategoryNeedType.parseNullable(json['need_type']),
      status: CategoryStatus.parse(json['status']),
      parentId: parentId as int?,
      isAvailableForTransactions: available,
      children: rawChildren == null
          ? const <Category>[]
          : rawChildren
                .map(
                  (item) =>
                      Category.fromJson(Map<String, dynamic>.from(item as Map)),
                )
                .toList(growable: false)
                .cast<Category>(),
    );
  }

  final int id;
  final String name;
  final CategoryType type;
  final String? icon;
  final CategoryNeedType? needType;
  final CategoryStatus status;
  final int? parentId;
  final bool isAvailableForTransactions;
  final List<Category> children;

  bool get isActive => status == CategoryStatus.active;
}
