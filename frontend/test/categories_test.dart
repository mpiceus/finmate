import 'dart:async';

import 'package:dio/dio.dart';
import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/core/network/api_exception.dart';
import 'package:finmate_app/core/theme/finmate_theme.dart';
import 'package:finmate_app/features/categories/data/categories_repository.dart';
import 'package:finmate_app/features/categories/data/models/category.dart';
import 'package:finmate_app/features/categories/data/models/category_page.dart';
import 'package:finmate_app/features/categories/presentation/providers/categories_controller.dart';
import 'package:finmate_app/features/categories/presentation/screens/categories_screen.dart';
import 'package:finmate_app/features/categories/presentation/screens/category_detail_screen.dart';
import 'package:finmate_app/features/categories/presentation/screens/category_form_screen.dart';
import 'package:finmate_app/features/categories/presentation/widgets/category_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Category models and API envelopes', () {
    test('parses nullable fields and a multi-level tree', () {
      final root = Category.fromJson(
        _json(
          1,
          children: [
            _json(2, parentId: 1, children: [_json(3, parentId: 2)]),
          ],
        ),
      );
      expect(root.icon, isNull);
      expect(root.needType, isNull);
      expect(root.children.single.children.single.id, 3);
    });

    test('rejects unknown enums and invalid children', () {
      expect(
        () => Category.fromJson(_json(1)..['category_type'] = 'TRANSFER'),
        throwsFormatException,
      );
      expect(
        () => Category.fromJson(_json(1)..['children'] = 'invalid'),
        throwsFormatException,
      );
    });

    test('parses flat pagination', () {
      final page = CategoryPage.fromJson({
        'categories': [_json(1)],
        'pagination': {
          'current_page': 1,
          'per_page': 30,
          'total': 31,
          'last_page': 2,
        },
      });
      expect(page.categories.single.id, 1);
      expect(page.pagination.hasMore, isTrue);
    });

    test('repository handles data.category and DELETE 204 boundary', () async {
      final client = _FakeClient(
        getResponse: {
          'success': true,
          'data': {'category': _json(7)},
        },
      );
      final repository = ApiCategoriesRepository(client);
      expect((await repository.getCategory(7)).id, 7);
      await repository.deactivateCategory(7);
      expect(client.deleted, '/categories/7');
    });

    test('repository rejects invalid detail envelope', () async {
      final repository = ApiCategoriesRepository(
        _FakeClient(getResponse: {'success': true, 'data': {}}),
      );
      await expectLater(repository.getCategory(1), throwsFormatException);
    });
  });

  group('Category drafts and business rules', () {
    test('create payload follows INCOME/EXPENSE rules', () {
      const expense = CategoryDraft(
        name: ' Food ',
        type: CategoryType.expense,
        needType: CategoryNeedType.essential,
        parentId: 4,
      );
      expect(expense.createPayload(), {
        'category_name': 'Food',
        'category_type': 'EXPENSE',
        'need_type': 'ESSENTIAL',
        'parent_category_id': 4,
      });
      expect(
        expense.copyWith(type: CategoryType.income).createPayload(),
        isNot(contains('need_type')),
      );
    });

    test('edit payload only sends changes and never category_type', () {
      final original = _category(2, parentId: 1);
      final draft = CategoryDraft.fromCategory(original)
          .copyWith(name: 'Changed', clearParent: true);
      expect(draft.changedPayload(original), {
        'category_name': 'Changed',
        'parent_category_id': null,
      });
      expect(draft.changedPayload(original), isNot(contains('category_type')));
    });

    test('descendant ids include every depth for cycle prevention', () {
      final root = _category(
        1,
        children: [
          _category(2, children: [_category(3)]),
        ],
      );
      expect(descendantIds(root), {2, 3});
    });

    test('status and availability remain independent', () {
      final category = _category(1, available: false);
      expect(category.status, CategoryStatus.active);
      expect(category.isAvailableForTransactions, isFalse);
    });
  });

  group('Categories controllers', () {
    test('type/status filters load independently', () async {
      final repository = _FakeRepository(tree: [_category(1)]);
      final container = _container(repository);
      addTearDown(container.dispose);
      final controller = container.read(categoriesControllerProvider.notifier);
      await controller.load();
      await controller.changeType(CategoryType.income);
      await controller.changeStatus(CategoriesStatusFilter.inactive);
      expect(repository.treeRequests, [
        'EXPENSE-all',
        'INCOME-all',
        'INCOME-inactive',
      ]);
    });

    test('stale tree response cannot overwrite a newer filter', () async {
      final expense = Completer<List<Category>>();
      final income = Completer<List<Category>>();
      final repository = _DeferredRepository(expense, income);
      final container = _container(repository);
      addTearDown(container.dispose);
      final controller = container.read(categoriesControllerProvider.notifier);
      final old = controller.load();
      final current = controller.changeType(CategoryType.income);
      income.complete([_category(2, type: CategoryType.income)]);
      await current;
      expense.complete([_category(1)]);
      await old;
      expect(container.read(categoriesControllerProvider).roots.single.id, 2);
    });

    test(
      'paged controller deduplicates and blocks concurrent load more',
      () async {
        final repository = _FakeRepository(
          pages: {
            1: _page([_category(1)], page: 1, lastPage: 2),
            2: _page([_category(1), _category(2)], page: 2, lastPage: 2),
          },
        );
        final container = _container(repository);
        addTearDown(container.dispose);
        final controller = container.read(categoriesPagedProvider.notifier);
        await controller.load();
        await Future.wait([controller.loadMore(), controller.loadMore()]);
        expect(container.read(categoriesPagedProvider).items.map((e) => e.id), [
          1,
          2,
        ]);
        expect(repository.pageRequests, [1, 2]);
      },
    );

    test('selector only returns available active categories', () async {
      final repository = _FakeRepository(
        tree: [_category(1), _category(2, available: false)],
      );
      final container = _container(repository);
      addTearDown(container.dispose);
      expect(
        await container.read(
          categorySelectorProvider(CategoryType.expense).future,
        ),
        hasLength(1),
      );
    });

    test('401 and 404 remain typed failures', () async {
      final repository = _FakeRepository(
        treeError: const UnauthorizedApiException('Expired'),
        detailError: const ClientApiException('Not found', 404),
      );
      final container = _container(repository);
      addTearDown(container.dispose);
      await container.read(categoriesControllerProvider.notifier).load();
      expect(
        container.read(categoriesControllerProvider).error,
        isA<UnauthorizedApiException>(),
      );
      await expectLater(
        container.read(categoryDetailProvider(404).future),
        throwsA(isA<ClientApiException>()),
      );
    });

    test('422 and network uncertainty preserve form draft', () async {
      for (final error in <Object>[
        const ValidationApiException('Invalid', {
          'category_name': ['Required'],
        }),
        const NetworkApiException(),
      ]) {
        final container = _container(_FakeRepository(mutationError: error));
        final controller = container.read(categoryMutationProvider.notifier);
        controller.updateDraft(const CategoryDraft(name: 'Preserved'));
        await controller.create();
        final state = container.read(categoryMutationProvider);
        expect(state.draft.name, 'Preserved');
        expect(state.isOutcomeUnknown, error is NetworkApiException);
        container.dispose();
      }
    });

    test('create/edit/deactivate/reactivate use exact payloads', () async {
      final repository = _FakeRepository();
      final container = _container(repository);
      addTearDown(container.dispose);
      final controller = container.read(categoryMutationProvider.notifier);
      controller.updateDraft(const CategoryDraft(name: 'Custom'));
      await controller.create();
      final original = _category(5);
      controller.startEdit(original);
      controller.updateDraft(
        CategoryDraft.fromCategory(original).copyWith(name: 'Renamed'),
      );
      await controller.edit(original);
      await controller.reactivate(original);
      await controller.deactivate(original);
      expect(repository.created.single['category_type'], 'EXPENSE');
      expect(repository.updated[0], {'category_name': 'Renamed'});
      expect(repository.updated[1], {'status': 'ACTIVE'});
      expect(repository.deactivated, [5]);
    });
  });

  group('Categories widgets', () {
    for (final size in const [Size(360, 800), Size(393, 852), Size(412, 917)]) {
      testWidgets('grid is responsive at ${size.width}x${size.height}', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await _pump(
          tester,
          const CategoriesScreen(),
          _FakeRepository(tree: [_category(1)]),
        );
        await tester.pumpAndSettle();
        expect(find.text('Categories'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('detail renders status separately from availability', (
      tester,
    ) async {
      final category = _category(4, available: false);
      await _pump(
        tester,
        const CategoryDetailScreen(categoryId: 4),
        _FakeRepository(detail: category),
      );
      await tester.pumpAndSettle();
      expect(find.text('ACTIVE'), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);
    });

    testWidgets(
      'edit type is immutable and excludes self/descendants from parent',
      (tester) async {
        final child = _category(2, parentId: 1);
        final root = _category(1, children: [child]);
        await _pump(
          tester,
          CategoryFormScreen(category: root),
          _FakeRepository(tree: [root]),
        );
        await tester.pumpAndSettle();
        expect(find.text('Cannot be changed.'), findsOneWidget);
        expect(
          find.byType(DropdownButtonFormField<CategoryType>),
          findsNothing,
        );
        await tester.tap(find.text('No parent'));
        await tester.pumpAndSettle();
        expect(find.text(root.name), findsOneWidget);
        expect(find.text(child.name), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('create switches to INCOME and removes need type', (
      tester,
    ) async {
      await _pump(tester, const CategoryFormScreen(), _FakeRepository());
      await tester.pumpAndSettle();
      expect(find.text('Need type'), findsOneWidget);
      await tester.tap(find.text('EXPENSE').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('INCOME').last);
      await tester.pumpAndSettle();
      expect(find.text('Need type'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('root create action is visible and the grid scrolls', (
      tester,
    ) async {
      final categories = List.generate(18, (index) => _category(index + 1));
      await _pump(
        tester,
        const CategoriesScreen(),
        _FakeRepository(tree: categories),
      );
      await tester.pumpAndSettle();
      expect(find.text('New Category'), findsOneWidget);
      expect(find.text('Category 18'), findsNothing);
      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -1800),
      );
      await tester.pumpAndSettle();
      expect(find.text('Category 18'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('nested action prefills parent and locks its type', (
      tester,
    ) async {
      final parent = _category(7, type: CategoryType.income);
      await _pump(
        tester,
        CategoryFormScreen(
          initialType: CategoryType.income,
          initialParentId: parent.id,
        ),
        _FakeRepository(tree: [parent]),
      );
      await tester.pumpAndSettle();
      expect(find.text('Add Subcategory'), findsNWidgets(2));
      expect(find.text('Inherited from the parent category.'), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<CategoryType>), findsNothing);
      expect(find.text(parent.name), findsOneWidget);
      final draft = ProviderScope.containerOf(
        tester.element(find.byType(CategoryFormScreen)),
      ).read(categoryMutationProvider).draft;
      expect(draft.type, CategoryType.income);
      expect(draft.parentId, parent.id);
    });

    testWidgets('category tiles have equal dimensions', (tester) async {
      await _pump(
        tester,
        const CategoriesScreen(),
        _FakeRepository(tree: [_category(1), _category(2), _category(3)]),
      );
      await tester.pumpAndSettle();
      final cards = find.byType(CategoryGridCard);
      expect(cards, findsNWidgets(3));
      final sizes = cards
          .evaluate()
          .map((element) => tester.getSize(find.byWidget(element.widget)))
          .toList();
      expect(sizes.toSet(), hasLength(1));
    });

    testWidgets('unknown icon uses neutral fallback and known icon loads SVG', (
      tester,
    ) async {
      await _pump(
        tester,
        Row(
          children: [
            CategoryIconTile(category: _category(1), size: 80),
            CategoryIconTile(category: _category(2, icon: 'food'), size: 80),
          ],
        ),
        _FakeRepository(),
      );
      expect(
        find.byKey(const ValueKey('category-icon-fallback')),
        findsOneWidget,
      );
      expect(find.byType(SvgPicture), findsOneWidget);
    });
  });
}

Future<void> _pump(
  WidgetTester tester,
  Widget home,
  CategoriesRepository repository,
) => tester.pumpWidget(
  ProviderScope(
    overrides: [categoriesRepositoryProvider.overrideWithValue(repository)],
    child: MaterialApp(theme: FinMateTheme.light(), home: home),
  ),
);

ProviderContainer _container(CategoriesRepository repository) =>
    ProviderContainer(
      overrides: [categoriesRepositoryProvider.overrideWithValue(repository)],
    );

Map<String, dynamic> _json(
  int id, {
  int? parentId,
  List<Map<String, dynamic>>? children,
}) {
  final json = <String, dynamic>{
    'category_id': id,
    'category_name': 'Category $id',
    'category_type': 'EXPENSE',
    'icon': null,
    'need_type': null,
    'status': 'ACTIVE',
    'parent_category_id': parentId,
    'is_available_for_transactions': true,
  };
  if (children != null) json['children'] = children;
  return json;
}

Category _category(
  int id, {
  CategoryType type = CategoryType.expense,
  CategoryStatus status = CategoryStatus.active,
  bool available = true,
  int? parentId,
  List<Category> children = const [],
  String? icon,
}) => Category(
  id: id,
  name: 'Category $id',
  type: type,
  status: status,
  parentId: parentId,
  isAvailableForTransactions: available,
  children: children,
  icon: icon,
);

CategoryPage _page(
  List<Category> categories, {
  int page = 1,
  int lastPage = 1,
}) => CategoryPage(
  categories: categories,
  pagination: CategoryPagination(
    currentPage: page,
    perPage: 30,
    total: categories.length,
    lastPage: lastPage,
  ),
);

class _FakeClient extends ApiClient {
  _FakeClient({required this.getResponse}) : super(Dio());
  final Map<String, dynamic> getResponse;
  String? deleted;
  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
  }) async => getResponse;
  @override
  Future<void> delete(String path, {Object? data}) async => deleted = path;
}

class _FakeRepository implements CategoriesRepository {
  _FakeRepository({
    this.tree = const [],
    this.pages = const {},
    this.detail,
    this.treeError,
    this.detailError,
    this.mutationError,
  });
  final List<Category> tree;
  final Map<int, CategoryPage> pages;
  final Category? detail;
  final Object? treeError;
  final Object? detailError;
  final Object? mutationError;
  final List<String> treeRequests = [];
  final List<int> pageRequests = [];
  final List<Map<String, dynamic>> created = [];
  final List<Map<String, dynamic>> updated = [];
  final List<int> deactivated = [];

  @override
  Future<List<Category>> getTree({
    required CategoryType type,
    CategoriesStatusFilter status = CategoriesStatusFilter.all,
  }) async {
    treeRequests.add('${type.wireValue}-${status.name}');
    if (treeError != null) throw treeError!;
    return tree;
  }

  @override
  Future<CategoryPage> getCategories({
    required CategoryType type,
    required CategoriesStatusFilter status,
    required int page,
    int perPage = 30,
    int? parentId,
    bool rootsOnly = false,
  }) async {
    pageRequests.add(page);
    return pages[page] ?? _page([]);
  }

  @override
  Future<Category> getCategory(int id) async {
    if (detailError != null) throw detailError!;
    return detail ?? _category(id);
  }

  @override
  Future<Category> createCategory(Map<String, dynamic> payload) async {
    created.add(payload);
    if (mutationError != null) throw mutationError!;
    return _category(99);
  }

  @override
  Future<Category> updateCategory(int id, Map<String, dynamic> payload) async {
    updated.add(payload);
    if (mutationError != null) throw mutationError!;
    return _category(id);
  }

  @override
  Future<void> deactivateCategory(int id) async {
    deactivated.add(id);
    if (mutationError != null) throw mutationError!;
  }
}

class _DeferredRepository extends _FakeRepository {
  _DeferredRepository(this.expense, this.income);
  final Completer<List<Category>> expense;
  final Completer<List<Category>> income;
  @override
  Future<List<Category>> getTree({
    required CategoryType type,
    CategoriesStatusFilter status = CategoriesStatusFilter.all,
  }) => type == CategoryType.expense ? expense.future : income.future;
}
