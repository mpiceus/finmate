import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import 'models/category.dart';
import 'models/category_page.dart';

enum CategoriesStatusFilter { all, active, inactive }

abstract interface class CategoriesRepository {
  Future<CategoryPage> getCategories({
    required CategoryType type,
    required CategoriesStatusFilter status,
    required int page,
    int perPage = 30,
    int? parentId,
    bool rootsOnly = false,
  });

  Future<List<Category>> getTree({
    required CategoryType type,
    CategoriesStatusFilter status = CategoriesStatusFilter.all,
  });
  Future<Category> getCategory(int id);
  Future<Category> createCategory(Map<String, dynamic> payload);
  Future<Category> updateCategory(int id, Map<String, dynamic> payload);
  Future<void> deactivateCategory(int id);
}

final categoriesRepositoryProvider = Provider<CategoriesRepository>(
  (ref) => ApiCategoriesRepository(ref.watch(apiClientProvider)),
);

class ApiCategoriesRepository implements CategoriesRepository {
  const ApiCategoriesRepository(this._client);
  final ApiClient _client;

  @override
  Future<CategoryPage> getCategories({
    required CategoryType type,
    required CategoriesStatusFilter status,
    required int page,
    int perPage = 30,
    int? parentId,
    bool rootsOnly = false,
  }) async {
    final query = <String, dynamic>{
      'type': type.wireValue,
      if (status != CategoriesStatusFilter.all)
        'status': status == CategoriesStatusFilter.active
            ? 'ACTIVE'
            : 'INACTIVE',
      'page': page,
      'per_page': perPage,
      'sort': 'category_name',
      'direction': 'asc',
    };
    if (rootsOnly || parentId != null) query['parent_id'] = parentId;
    final response = await _client.get('/categories', query: query);
    return CategoryPage.fromJson(_data(response));
  }

  @override
  Future<List<Category>> getTree({
    required CategoryType type,
    CategoriesStatusFilter status = CategoriesStatusFilter.all,
  }) async {
    final response = await _client.get(
      '/categories',
      query: {
        'type': type.wireValue,
        if (status != CategoriesStatusFilter.all)
          'status': status == CategoriesStatusFilter.active
              ? 'ACTIVE'
              : 'INACTIVE',
        'tree': true,
        'sort': 'category_name',
        'direction': 'asc',
      },
    );
    final categories = _data(response)['categories'];
    if (categories is! List) {
      throw const FormatException('Invalid category tree response');
    }
    return categories
        .map(
          (item) => Category.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList(growable: false);
  }

  @override
  Future<Category> getCategory(int id) async =>
      _category(await _client.get('/categories/$id'));

  @override
  Future<Category> createCategory(Map<String, dynamic> payload) async =>
      _category(await _client.post('/categories', data: payload));

  @override
  Future<Category> updateCategory(int id, Map<String, dynamic> payload) async =>
      _category(await _client.patch('/categories/$id', data: payload));

  @override
  Future<void> deactivateCategory(int id) => _client.delete('/categories/$id');
}

Map<String, dynamic> _data(Map<String, dynamic> response) {
  final data = response['data'];
  if (data is! Map) throw const FormatException('Invalid API response data');
  return Map<String, dynamic>.from(data);
}

Category _category(Map<String, dynamic> response) {
  final category = _data(response)['category'];
  if (category is! Map) {
    throw const FormatException('Invalid category response data');
  }
  return Category.fromJson(Map<String, dynamic>.from(category));
}
