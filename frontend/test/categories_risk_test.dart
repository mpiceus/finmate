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
import 'package:finmate_app/features/categories/presentation/widgets/hierarchical_category_selector.dart';
import 'package:finmate_app/features/transactions/presentation/widgets/transaction_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('TC-UT-CAT-034 clear need type', () {
    final original = Category(id: 1, name: 'Food', type: CategoryType.expense,
      status: CategoryStatus.active, isAvailableForTransactions: true,
      needType: CategoryNeedType.want);
    expect(CategoryDraft.fromCategory(original).copyWith(clearNeedType: true)
      .changedPayload(original), {'need_type': null});
  });
  test('TC-UT-CAT-035 clear parent', () {
    final original = _category(3, parentId: 2);
    expect(CategoryDraft.fromCategory(original).copyWith(clearParent: true)
      .changedPayload(original), {'parent_category_id': null});
  });
  test('TC-UT-CAT-036 unchanged edit skips PATCH', () async {
    final repo = _FakeRepository();
    final c = _container(repo);
    addTearDown(c.dispose);
    final original = _category(5);
    final m = c.read(categoryMutationProvider.notifier);
    m.startEdit(original);
    expect(await m.edit(original), same(original));
    expect(repo.updated, isEmpty);
  });
  test('TC-UT-CAT-037 stale page after type change', () async {
    final repo = _RiskRepository();
    final c = _container(repo);
    addTearDown(c.dispose);
    final m = c.read(categoriesPagedProvider.notifier);
    await m.load();
    final old = m.loadMore();
    await m.changeType(CategoryType.income);
    repo.next.complete(_page([_category(2)], page: 2, lastPage: 2));
    await old;
    final state = c.read(categoriesPagedProvider);
    expect(state.items.map((x) => x.id), [9]);
    expect(state.isLoadingMore, isFalse);
  });
  test('TC-UT-CAT-038 page failure permits retry', () async {
    final repo = _RiskRepository()..failPage = true;
    final c = _container(repo);
    addTearDown(c.dispose);
    final m = c.read(categoriesPagedProvider.notifier);
    await m.load();
    await m.loadMore();
    expect(c.read(categoriesPagedProvider).items.map((x) => x.id), [1]);
    expect(c.read(categoriesPagedProvider).canLoadMore, isTrue);
    repo.next.complete(_page([_category(2)], page: 2, lastPage: 2));
    await m.loadMore();
    expect(c.read(categoriesPagedProvider).items.map((x) => x.id), [1,2]);
  });
  test('TC-UT-CAT-039 draft edit preserves pending state', () async {
    final repo = _RiskRepository();
    final c = _container(repo);
    addTearDown(c.dispose);
    final m = c.read(categoryMutationProvider.notifier);
    m.updateDraft(const CategoryDraft(name: 'A'));
    final pending = m.create();
    m.updateDraft(const CategoryDraft(name: 'B'));
    final submitting = c.read(categoryMutationProvider).isSubmitting;
    repo.pendingCreate.complete(_category(99));
    await pending;
    expect(submitting, isTrue);
  });
  test('TC-UT-CAT-040 navigate three levels and return root', () async {
    final leaf = _category(3, parentId: 2);
    final child = _category(2, parentId: 1, children: [leaf]);
    final root = _category(1, children: [child]);
    final c = _container(_FakeRepository(tree: [root]));
    addTearDown(c.dispose);
    final m = c.read(categoriesControllerProvider.notifier);
    await m.load();
    m.openChildren(root);
    expect(c.read(categoriesControllerProvider).visibleCategories.map((x)=>x.id), [2]);
    m.openChildren(child);
    expect(c.read(categoriesControllerProvider).visibleCategories.map((x)=>x.id), [3]);
    m.goToDepth(0);
    expect(c.read(categoriesControllerProvider).visibleCategories.map((x)=>x.id), [1]);
  });
  testWidgets('TC-IT-CAT-182 empty name blocks POST', (tester) async {
    final repo = _RiskRepository();
    await _riskForm(tester, repo);
    await _submitCreate(tester);
    expect(find.text('Category name is required.'), findsOneWidget);
    expect(repo.created, isEmpty);
  });
  for (final length in [100, 101]) {
    testWidgets('TC-IT-CAT-${length == 100 ? 183 : 184} name boundary $length', (tester) async {
      final repo = _RiskRepository();
      await _riskForm(tester, repo);
      await tester.enterText(find.byType(TextFormField), List.filled(length, 'A').join());
      await _submitCreate(tester);
      if (length == 100) {
        expect(repo.created.single['category_name'], hasLength(100));
      } else {
        expect(repo.created.single['category_name'], List.filled(100, 'A').join());
      }
    });
  }
  testWidgets('TC-IT-CAT-185 expense root payload', (tester) async {
    final repo = _RiskRepository();
    await _riskForm(tester, repo);
    await tester.enterText(find.byType(TextFormField), 'Food');
    await tester.tap(find.byType(DropdownButtonFormField<CategoryNeedType?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('WANT').last);
    await tester.pumpAndSettle();
    await _submitCreate(tester);
    expect(repo.created.single, {'category_name':'Food','category_type':'EXPENSE','need_type':'WANT'});
  });
  testWidgets('TC-IT-CAT-186 income root payload', (tester) async {
    final repo = _RiskRepository();
    await _riskForm(tester, repo, form: const CategoryFormScreen(initialType: CategoryType.income));
    await tester.enterText(find.byType(TextFormField), 'Salary');
    await _submitCreate(tester);
    expect(repo.created.single, {'category_name':'Salary','category_type':'INCOME'});
  });
  testWidgets('TC-IT-CAT-187 type change clears selected parent', (tester) async {
    final repo = _RiskRepository(tree: [_category(2)]);
    await _riskForm(tester, repo);
    final c = ProviderScope.containerOf(tester.element(find.byType(CategoryFormScreen)));
    await tester.tap(find.text('No parent'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Category 2').last);
    await tester.pumpAndSettle();
    expect(c.read(categoryMutationProvider).draft.parentId, 2);
    await tester.tap(find.text('EXPENSE').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('INCOME').last);
    await tester.pumpAndSettle();
    expect(c.read(categoryMutationProvider).draft.parentId, isNull);
  });
  testWidgets('TC-IT-CAT-188 edit exposes icon change interaction', (tester) async {
    final repo = _RiskRepository();
    await _riskForm(tester, repo, form: CategoryFormScreen(category: _category(5, icon: 'food')));
    final iconTile = find.byType(CategoryIconTile);
    expect(iconTile, findsOneWidget);
    await tester.ensureVisible(iconTile);
    await tester.tap(iconTile);
    await tester.pumpAndSettle();
    // Current UI has no icon picker; this is the expected user-facing capability.
    expect(find.text('transport'), findsWidgets, reason: 'FR-CAT-04 requires an editable icon');
  });
  testWidgets('TC-IT-CAT-189 editing during pending POST cannot resubmit', (tester) async {
    final repo = _RiskRepository();
    await _riskForm(tester, repo);
    await tester.enterText(find.byType(TextFormField), 'A');
    await _submitCreate(tester);
    expect(repo.created, hasLength(1));
    await tester.enterText(find.byType(TextFormField), 'B');
    await tester.pump();
    final button = find.widgetWithText(FilledButton, 'Create category');
    if (button.evaluate().isNotEmpty) {
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
    }
    expect(repo.created, hasLength(1));
  });

  testWidgets('TC-IT-CAT-190 create third level', (tester) async {
    final parent = _category(2, parentId: 1);
    final repo = _RiskRepository(tree: [_category(1, children: [parent])]);
    await _riskForm(tester, repo, form: const CategoryFormScreen(initialParentId: 2));
    await tester.enterText(find.byType(TextFormField), 'C');
    await _submitCreate(tester);
    expect(repo.created.single, {'category_name':'C','category_type':'EXPENSE','parent_category_id':2});
  });
  testWidgets('TC-IT-CAT-191 excludes all descendants as parent', (tester) async {
    final root = _category(1, children: [_category(2, parentId:1, children: [_category(3,parentId:2)])]);
    final repo = _RiskRepository(tree: [root,_category(4)]);
    await _riskForm(tester, repo, form: CategoryFormScreen(category: root));
    await tester.tap(find.text('No parent'));
    await tester.pumpAndSettle();
    expect(find.text('Category 2'), findsNothing);
    expect(find.text('Category 3'), findsNothing);
    expect(find.text('Category 4'), findsWidgets);
    // The root name remains in the form text field, not a parent option.
    expect(find.text('Category 1'), findsOneWidget);
  });
  testWidgets('TC-IT-CAT-192 select third level and show breadcrumb', (tester) async {
    final tree = [_category(1, children: [_category(2,parentId:1,children:[_category(3,parentId:2)])])];
    int? selected;
    await _pump(tester, Scaffold(body: StatefulBuilder(builder: (context,setState) =>
      HierarchicalCategorySelector(categories:tree,value:selected,onChanged:(id)=>setState(()=>selected=id)))), _FakeRepository());
    await tester.tap(find.byKey(const Key('transaction-category-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('category-expand-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('category-expand-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('category-node-3')));
    await tester.pumpAndSettle();
    expect(selected,3);
    expect(find.text('Category 1 > Category 2 > Category 3'),findsOneWidget);
  });
  testWidgets('TC-IT-CAT-193 search preserves matching ancestor branch', (tester) async {
    final tree = [_category(1,children:[_category(2,parentId:1,children:[_category(3,parentId:2)])]),_category(4)];
    await _pump(tester, Scaffold(body: HierarchicalCategorySelector(categories:tree,value:null,onChanged:(_){})),_FakeRepository());
    await tester.tap(find.byKey(const Key('transaction-category-selector')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('category-search')),'category 3');
    await tester.pumpAndSettle();
    for(final id in [1,2,3]) {
      expect(find.byKey(Key('category-node-$id')),findsOneWidget);
    }
    expect(find.byKey(const Key('category-node-4')),findsNothing);
  });
  testWidgets('TC-IT-CAT-194 transaction dropdown excludes unavailable nodes', (tester) async {
    int? selected;
    final tree = [
      _category(1, status: CategoryStatus.inactive, available: false),
      _category(2, available: false),
      _category(3, children: [
        _category(4, parentId: 3, available: false),
        _category(5, parentId: 3),
      ]),
    ];
    await _pump(tester, Scaffold(body: TransactionCategoryDropdown(
      label: 'Expense Category', categories: tree, value: null,
      onChanged: (id) => selected = id)), _FakeRepository());
    await tester.tap(find.byKey(const Key('transaction-category-selector')));
    await tester.pumpAndSettle();
    for (final id in [1, 2]) {
      expect(find.byKey(Key('category-node-$id')), findsNothing);
    }
    await tester.tap(find.byKey(const Key('category-expand-3')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('category-node-4')), findsNothing);
    expect(selected, isNull);
    await tester.tap(find.byKey(const Key('category-node-5')));
    await tester.pumpAndSettle();
    expect(selected, 5);
  });

  for (final active in [true,false]) {
    test('TC-IT-CAT-${active ? 195 : 196} tree query', () async {
      final client = _QueryClient();
      await ApiCategoriesRepository(client).getTree(
        type: active ? CategoryType.income : CategoryType.expense,
        status: active ? CategoriesStatusFilter.active : CategoriesStatusFilter.all);
      expect(client.path, '/categories');
      expect(client.query, {'type':active?'INCOME':'EXPENSE',
        if(active) 'status':'ACTIVE', 'tree':true,'sort':'category_name','direction':'asc'});
    });
  }
  testWidgets('TC-IT-CAT-197 confirmed deactivate sends DELETE', (tester) async {
    final client = _QueryClient();
    await _riskDetail(tester, ApiCategoriesRepository(client));
    await _confirm(tester);
    expect(client.deleted,'/categories/5');
  });
  test('TC-IT-CAT-198 mutation refreshes cached providers', () async {
    final repo = _StatusRepository();
    final c = _container(repo);
    addTearDown(c.dispose);
    await c.read(categoryDetailProvider(5).future);
    await c.read(categoryTreeProvider(CategoryType.expense).future);
    await c.read(categorySelectorProvider(CategoryType.expense).future);
    await c.read(categoriesPagedProvider.notifier).load();
    await c.read(categoriesControllerProvider.notifier).load();
    expect(c.read(categoriesPagedProvider).items.single.name, 'Category 5');
    expect(c.read(categoriesControllerProvider).visibleCategories.single.name, 'Category 5');
    final pagesBefore = repo.pageRequests.length;
    final treesBefore = repo.treeRequests.length;
    final detailsBefore = repo.detailRequests;
    final m = c.read(categoryMutationProvider.notifier);
    m.startEdit(_category(5));
    m.updateDraft(const CategoryDraft(name:'Renamed'));
    expect(await m.edit(_category(5)), isNotNull);
    expect(repo.updated.single, {'category_name':'Renamed'});
    await c.pump();
    expect(c.read(categoriesControllerProvider).visibleCategories.single.name, 'Renamed');
    expect(repo.treeRequests.length, greaterThan(treesBefore));
    final refreshedTrees = repo.treeRequests.length;
    expect((await c.read(categoryDetailProvider(5).future)).name,'Renamed');
    expect(repo.detailRequests, greaterThan(detailsBefore));
    expect((await c.read(categoryTreeProvider(CategoryType.expense).future)).single.name,'Renamed');
    expect((await c.read(categorySelectorProvider(CategoryType.expense).future)).single.name,'Renamed');
    expect(repo.treeRequests.length, greaterThanOrEqualTo(refreshedTrees + 2));
    expect(c.read(categoriesPagedProvider).items, isEmpty);
    await c.read(categoriesPagedProvider.notifier).load();
    expect(repo.pageRequests.length, pagesBefore + 1);
    expect(c.read(categoriesPagedProvider).items.single.name, 'Renamed');
  });
  testWidgets('TC-IT-CAT-199 failed tree does not mislabel parent', (tester) async {
    await _riskDetail(tester,_FakeRepository(detail:_category(5,parentId:2),treeError:const NetworkApiException()));
    expect(find.text('No parent'),findsNothing);
  });
  testWidgets('TC-IT-CAT-200 cancel deactivate', (tester) async {
    final repo = _StatusRepository();
    await _riskDetail(tester,repo);
    await _openDeactivate(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repo.deactivated,isEmpty);
  });
  testWidgets('TC-IT-CAT-201 parent deactivation warning', (tester) async {
    final root = _category(5,children:[_category(6,parentId:5)]);
    final repo = _FakeRepository(detail:root,tree:[root]);
    await _riskDetail(tester,repo);
    await _openDeactivate(tester);
    expect(find.textContaining('children keep their status'),findsOneWidget);
    expect(repo.deactivated,isEmpty);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
  });
  testWidgets('TC-IT-CAT-202 deactivate updates detail', (tester) async {
    final repo = _StatusRepository();
    await _riskDetail(tester,repo);
    await _confirm(tester);
    expect(repo.deactivated,[5]);
    expect(find.text('INACTIVE'),findsOneWidget);
    expect(find.text('Unavailable'),findsOneWidget);
  });
  testWidgets('TC-IT-CAT-203 reactivate updates detail', (tester) async {
    final repo = _StatusRepository()..active=false;
    await _riskDetail(tester,repo);
    final button = find.widgetWithText(OutlinedButton,'Reactivate');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(repo.updated.single,{'status':'ACTIVE'});
    expect(find.text('ACTIVE'),findsOneWidget);
    expect(find.text('Available'),findsOneWidget);
  });

}
class _RiskRepository extends _FakeRepository {
  _RiskRepository({super.tree});
  final next = Completer<CategoryPage>();
  final pendingCreate = Completer<Category>();
  bool failPage = false;
  @override
  Future<CategoryPage> getCategories({required CategoryType type,
    required CategoriesStatusFilter status, required int page,
    int perPage = 30, int? parentId, bool rootsOnly = false}) async {
    if (type == CategoryType.income) return _page([_category(9, type: type)]);
    if (page == 1) return _page([_category(1)], lastPage: 2);
    if (failPage) { failPage = false; throw const NetworkApiException(); }
    return next.future;
  }
  @override
  Future<Category> createCategory(Map<String,dynamic> payload) {
    created.add(payload);
    return pendingCreate.future;
  }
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

Future<void> _riskForm(WidgetTester tester, CategoriesRepository repo,
    {CategoryFormScreen form = const CategoryFormScreen()}) async {
  tester.view.physicalSize = const Size(480, 1300);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await _pump(tester, form, repo);
  await tester.pumpAndSettle();
}
Future<void> _submitCreate(WidgetTester tester) async {
  final button = find.widgetWithText(FilledButton, 'Create category');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pump();
}

class _QueryClient extends ApiClient {
  _QueryClient():super(Dio());
  String? path,deleted;
  Map<String,dynamic>? query;
  @override
  Future<Map<String,dynamic>> get(String path,{Map<String,dynamic>? query}) async {
    this.path=path; this.query=query;
    return {'data':path=='/categories/5'?{'category':_json(5)}:{'categories':[_json(5)]}};
  }
  @override
  Future<void> delete(String path,{Object? data}) async {deleted=path;}
}
class _StatusRepository extends _FakeRepository {
  int detailRequests=0;
  bool active=true;
  String name='Category 5';
  Category get current=>Category(id:5,name:name,type:CategoryType.expense,
    status:active?CategoryStatus.active:CategoryStatus.inactive,isAvailableForTransactions:active);
  @override
  Future<Category> getCategory(int id) async {detailRequests++; return current;}
  @override
  Future<List<Category>> getTree({required CategoryType type,CategoriesStatusFilter status=CategoriesStatusFilter.all}) async {
    treeRequests.add('${type.wireValue}-${status.name}');
    return [current];
  }
  @override
  Future<CategoryPage> getCategories({required CategoryType type,required CategoriesStatusFilter status,required int page,int perPage=30,int? parentId,bool rootsOnly=false}) async {pageRequests.add(page); return _page([current]);}
  @override
  Future<Category> updateCategory(int id,Map<String,dynamic> payload) async {
    updated.add(payload);
    if(payload.containsKey('status')) active=payload['status']=='ACTIVE';
    if(payload.containsKey('category_name')) name=payload['category_name'] as String;
    return current;
  }
  @override
  Future<void> deactivateCategory(int id) async {deactivated.add(id);active=false;}
}
Future<void> _riskDetail(WidgetTester tester,CategoriesRepository repo) async {
  tester.view.physicalSize=const Size(480,1300);
  tester.view.devicePixelRatio=1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await _pump(tester,const CategoryDetailScreen(categoryId:5),repo);
  await tester.pumpAndSettle();
}
Future<void> _openDeactivate(WidgetTester tester) async {
  final button=find.widgetWithText(OutlinedButton,'Deactivate');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}
Future<void> _confirm(WidgetTester tester) async {
  await _openDeactivate(tester);
  await tester.tap(find.widgetWithText(FilledButton,'Deactivate'));
  await tester.pumpAndSettle();
}
