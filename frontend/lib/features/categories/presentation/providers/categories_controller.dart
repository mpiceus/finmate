import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/categories_repository.dart';
import '../../data/models/category.dart';
import '../../data/models/category_page.dart';

enum CategoriesLoadStatus { initial, loading, success, empty, error }

class CategoriesState {
  const CategoriesState({
    this.type = CategoryType.expense,
    this.statusFilter = CategoriesStatusFilter.all,
    this.status = CategoriesLoadStatus.initial,
    this.roots = const [],
    this.path = const [],
    this.error,
  });

  final CategoryType type;
  final CategoriesStatusFilter statusFilter;
  final CategoriesLoadStatus status;
  final List<Category> roots;
  final List<Category> path;
  final Object? error;

  List<Category> get visibleCategories =>
      path.isEmpty ? roots : path.last.children;

  CategoriesState copyWith({
    CategoryType? type,
    CategoriesStatusFilter? statusFilter,
    CategoriesLoadStatus? status,
    List<Category>? roots,
    List<Category>? path,
    Object? error,
    bool clearError = false,
  }) => CategoriesState(
    type: type ?? this.type,
    statusFilter: statusFilter ?? this.statusFilter,
    status: status ?? this.status,
    roots: roots ?? this.roots,
    path: path ?? this.path,
    error: clearError ? null : error ?? this.error,
  );
}

final categoriesControllerProvider =
    NotifierProvider<CategoriesController, CategoriesState>(
      CategoriesController.new,
    );

class CategoriesController extends Notifier<CategoriesState> {
  int _generation = 0;
  CategoriesRepository get _repository =>
      ref.read(categoriesRepositoryProvider);

  @override
  CategoriesState build() => const CategoriesState();

  Future<void> load() async {
    final generation = ++_generation;
    state = state.copyWith(
      status: CategoriesLoadStatus.loading,
      roots: const [],
      path: const [],
      clearError: true,
    );
    try {
      final roots = await _repository.getTree(
        type: state.type,
        status: state.statusFilter,
      );
      if (generation != _generation) return;
      state = state.copyWith(
        status: roots.isEmpty
            ? CategoriesLoadStatus.empty
            : CategoriesLoadStatus.success,
        roots: roots,
        path: const [],
        clearError: true,
      );
    } catch (error) {
      if (generation != _generation) return;
      state = state.copyWith(status: CategoriesLoadStatus.error, error: error);
    }
  }

  Future<void> changeType(CategoryType type) async {
    if (type == state.type) return;
    _generation++;
    state = state.copyWith(type: type, path: const []);
    await load();
  }

  Future<void> changeStatus(CategoriesStatusFilter filter) async {
    if (filter == state.statusFilter) return;
    _generation++;
    state = state.copyWith(statusFilter: filter, path: const []);
    await load();
  }

  void openChildren(Category category) {
    if (category.children.isEmpty) return;
    state = state.copyWith(path: [...state.path, category]);
  }

  void goToDepth(int depth) {
    if (depth < 0 || depth > state.path.length) return;
    state = state.copyWith(path: state.path.take(depth).toList());
  }

  Future<void> refreshAfterMutation() => load();
}

final categoryDetailProvider = FutureProvider.family<Category, int>(
  (ref, id) => ref.watch(categoriesRepositoryProvider).getCategory(id),
  retry: (_, _) => null,
);

final categoryTreeProvider =
    FutureProvider.family<List<Category>, CategoryType>(
      (ref, type) => ref
          .watch(categoriesRepositoryProvider)
          .getTree(type: type, status: CategoriesStatusFilter.all),
      retry: (_, _) => null,
    );

final categorySelectorProvider =
    FutureProvider.family<List<Category>, CategoryType>((ref, type) async {
      final roots = await ref
          .watch(categoriesRepositoryProvider)
          .getTree(type: type, status: CategoriesStatusFilter.active);
      return _flatten(roots)
          .where((category) => category.isAvailableForTransactions)
          .toList(growable: false);
    }, retry: (_, _) => null);

List<Category> _flatten(List<Category> categories) => [
  for (final category in categories) ...[
    category,
    ..._flatten(category.children),
  ],
];

class CategoriesPagedState {
  const CategoriesPagedState({
    this.type = CategoryType.expense,
    this.items = const [],
    this.pagination,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });
  final CategoryType type;
  final List<Category> items;
  final CategoryPagination? pagination;
  final bool isLoading;
  final bool isLoadingMore;
  final Object? error;
  bool get canLoadMore => pagination?.hasMore == true && !isLoadingMore;
}

final categoriesPagedProvider =
    NotifierProvider<CategoriesPagedController, CategoriesPagedState>(
      CategoriesPagedController.new,
    );

class CategoriesPagedController extends Notifier<CategoriesPagedState> {
  int _generation = 0;
  @override
  CategoriesPagedState build() => const CategoriesPagedState();

  Future<void> changeType(CategoryType type) async {
    if (type == state.type) return;
    _generation++;
    state = CategoriesPagedState(type: type);
    await load();
  }

  Future<void> load() async {
    final generation = ++_generation;
    final type = state.type;
    state = CategoriesPagedState(type: type, isLoading: true);
    try {
      final page = await ref
          .read(categoriesRepositoryProvider)
          .getCategories(
            type: type,
            status: CategoriesStatusFilter.active,
            page: 1,
          );
      if (generation != _generation) return;
      state = CategoriesPagedState(
        type: type,
        items: page.categories,
        pagination: page.pagination,
      );
    } catch (error) {
      if (generation != _generation) return;
      state = CategoriesPagedState(type: type, error: error);
    }
  }

  Future<void> loadMore() async {
    if (!state.canLoadMore) return;
    final generation = _generation;
    state = CategoriesPagedState(
      type: state.type,
      items: state.items,
      pagination: state.pagination,
      isLoadingMore: true,
    );
    try {
      final page = await ref
          .read(categoriesRepositoryProvider)
          .getCategories(
            type: state.type,
            status: CategoriesStatusFilter.active,
            page: state.pagination!.currentPage + 1,
          );
      if (generation != _generation) return;
      final unique = <int, Category>{
        for (final item in state.items) item.id: item,
      };
      for (final item in page.categories) {
        unique[item.id] = item;
      }
      state = CategoriesPagedState(
        type: state.type,
        items: unique.values.toList(growable: false),
        pagination: page.pagination,
      );
    } catch (error) {
      if (generation != _generation) return;
      state = CategoriesPagedState(
        type: state.type,
        items: state.items,
        pagination: state.pagination,
        error: error,
      );
    }
  }
}

class CategoryDraft {
  const CategoryDraft({
    this.name = '',
    this.type = CategoryType.expense,
    this.icon,
    this.needType,
    this.parentId,
  });

  factory CategoryDraft.fromCategory(Category category) => CategoryDraft(
    name: category.name,
    type: category.type,
    icon: category.icon,
    needType: category.needType,
    parentId: category.parentId,
  );

  final String name;
  final CategoryType type;
  final String? icon;
  final CategoryNeedType? needType;
  final int? parentId;

  CategoryDraft copyWith({
    String? name,
    CategoryType? type,
    String? icon,
    CategoryNeedType? needType,
    int? parentId,
    bool clearIcon = false,
    bool clearNeedType = false,
    bool clearParent = false,
  }) => CategoryDraft(
    name: name ?? this.name,
    type: type ?? this.type,
    icon: clearIcon ? null : icon ?? this.icon,
    needType: clearNeedType ? null : needType ?? this.needType,
    parentId: clearParent ? null : parentId ?? this.parentId,
  );

  Map<String, dynamic> createPayload() => {
    'category_name': name.trim(),
    'category_type': type.wireValue,
    if (icon != null) 'icon': icon,
    if (type == CategoryType.expense && needType != null)
      'need_type': needType!.wireValue,
    if (parentId != null) 'parent_category_id': parentId,
  };

  Map<String, dynamic> changedPayload(Category original) {
    final payload = <String, dynamic>{};
    if (name.trim() != original.name) payload['category_name'] = name.trim();
    if (icon != original.icon) payload['icon'] = icon;
    if (needType != original.needType) {
      payload['need_type'] = needType?.wireValue;
    }
    if (parentId != original.parentId) {
      payload['parent_category_id'] = parentId;
    }
    return payload;
  }
}

class CategoryMutationState {
  const CategoryMutationState({
    this.draft = const CategoryDraft(),
    this.isSubmitting = false,
    this.error,
    this.validationErrors = const {},
    this.isOutcomeUnknown = false,
    this.result,
  });
  final CategoryDraft draft;
  final bool isSubmitting;
  final Object? error;
  final Map<String, List<String>> validationErrors;
  final bool isOutcomeUnknown;
  final Category? result;
}

final categoryMutationProvider =
    NotifierProvider<CategoryMutationController, CategoryMutationState>(
      CategoryMutationController.new,
    );

class CategoryMutationController extends Notifier<CategoryMutationState> {
  CategoriesRepository get _repository =>
      ref.read(categoriesRepositoryProvider);
  @override
  CategoryMutationState build() => const CategoryMutationState();

  void startCreate({CategoryType type = CategoryType.expense, int? parentId}) =>
      state = CategoryMutationState(
        draft: CategoryDraft(type: type, parentId: parentId),
      );
  void startEdit(Category category) => state = CategoryMutationState(
    draft: CategoryDraft.fromCategory(category),
  );
  void updateDraft(CategoryDraft draft) => state = CategoryMutationState(
    draft: draft,
    validationErrors: state.validationErrors,
  );

  Future<Category?> create() =>
      _mutate(() => _repository.createCategory(state.draft.createPayload()));

  Future<Category?> edit(Category original) {
    final payload = state.draft.changedPayload(original);
    if (payload.isEmpty) return Future.value(original);
    return _mutate(() => _repository.updateCategory(original.id, payload));
  }

  Future<Category?> reactivate(Category category) => _mutate(
    () => _repository.updateCategory(category.id, const {'status': 'ACTIVE'}),
  );

  Future<bool> deactivate(Category category) async {
    final draft = state.draft;
    state = CategoryMutationState(draft: draft, isSubmitting: true);
    try {
      await _repository.deactivateCategory(category.id);
      state = CategoryMutationState(draft: draft);
      _invalidate(category.id, category.type);
      return true;
    } on NetworkApiException catch (error) {
      state = CategoryMutationState(
        draft: draft,
        error: error,
        isOutcomeUnknown: true,
      );
    } catch (error) {
      state = CategoryMutationState(draft: draft, error: error);
    }
    return false;
  }

  Future<Category?> _mutate(Future<Category> Function() action) async {
    final draft = state.draft;
    state = CategoryMutationState(draft: draft, isSubmitting: true);
    try {
      final category = await action();
      state = CategoryMutationState(draft: draft, result: category);
      _invalidate(category.id, category.type);
      return category;
    } on ValidationApiException catch (error) {
      state = CategoryMutationState(
        draft: draft,
        error: error,
        validationErrors: error.errors,
      );
    } on NetworkApiException catch (error) {
      state = CategoryMutationState(
        draft: draft,
        error: error,
        isOutcomeUnknown: true,
      );
    } catch (error) {
      state = CategoryMutationState(draft: draft, error: error);
    }
    return null;
  }

  void _invalidate(int id, CategoryType type) {
    ref.invalidate(categoryDetailProvider(id));
    ref.invalidate(categoryTreeProvider(type));
    ref.invalidate(categorySelectorProvider(type));
    ref.invalidate(categoriesPagedProvider);
    ref.read(categoriesControllerProvider.notifier).refreshAfterMutation();
  }
}

Set<int> descendantIds(Category category) => {
  for (final child in category.children) ...{child.id, ...descendantIds(child)},
};
