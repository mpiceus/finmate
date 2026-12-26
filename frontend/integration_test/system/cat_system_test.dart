import 'package:finmate_app/core/auth/app_session.dart';
import 'package:finmate_app/features/categories/data/categories_repository.dart';
import 'package:finmate_app/features/categories/data/models/category.dart';
import 'package:finmate_app/features/categories/presentation/screens/category_form_screen.dart';
import 'package:finmate_app/features/categories/presentation/screens/category_detail_screen.dart';
import 'package:finmate_app/features/categories/presentation/widgets/category_widgets.dart';
import 'package:finmate_app/features/accounts/data/accounts_repository.dart';
import 'package:finmate_app/features/transactions/data/transactions_repository.dart';
import 'package:finmate_app/features/transactions/presentation/providers/transactions_controller.dart';
import 'package:finmate_app/features/categories/presentation/widgets/hierarchical_category_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'helpers/st_app.dart';
import 'helpers/st_auth.dart';
import 'helpers/st_config.dart';
import 'helpers/st_ui.dart';
import 'helpers/st_api.dart';

String prefix(String tc) => 'ST-CAT-$tc-${DateTime.now().microsecondsSinceEpoch}';

Future<ProviderContainer> startCat(WidgetTester t) async {
  final c = await startStApp(t);
  await login(t, StConfig.emailA, StConfig.passwordA);
  return c;
}

CategoriesRepository repo(ProviderContainer c) =>
    c.read(categoriesRepositoryProvider);

Future<Category> seed(ProviderContainer c, String name, {int? parent, String? icon}) =>
    repo(c).createCategory({
      'category_name': name, 'category_type': 'EXPENSE',
      if (parent != null) 'parent_category_id': parent,
      if (icon != null) 'icon': icon,
    });

Future<void> openCategories(WidgetTester t) async {
  await tapVisible(t, find.bySemanticsLabel('Categories').hitTestable());
  await waitFor(t, find.byType(CustomScrollView));
}

Future<void> openDetail(WidgetTester t, String name) async {
  final target = find.byTooltip('View $name details');
  await t.scrollUntilVisible(target, 250,
      scrollable: find.descendant(of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable)).first);
  await tapVisible(t, target);
  await waitFor(t, find.byType(CategoryDetailScreen));
  await t.scrollUntilVisible(find.text('Edit category'), 200, scrollable: find.byType(Scrollable).last);
}

Future<void> openEdit(WidgetTester t) async {
  await tapVisible(t, find.text('Edit category'));
  await waitFor(t, find.byType(CategoryFormScreen));
  await waitFor(t, find.byType(TextFormField));
  await t.scrollUntilVisible(find.byType(CategorySelector), 150, scrollable: find.byType(Scrollable).last);
  await t.pumpAndSettle();
}

Future<void> saveEdit(WidgetTester t) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await t.scrollUntilVisible(find.text('Save changes'), 180, scrollable: find.byType(Scrollable).last);
  await tapVisible(t, find.text('Save changes'));
  await waitFor(t, find.byType(CategoryDetailScreen));
}

Future<Category> readNamed(ProviderContainer c, String name) async {
  final roots = await repo(c).getTree(type: CategoryType.expense);
  Iterable<Category> flatten(List<Category> nodes) sync* {
    for (final n in nodes) { yield n; yield* flatten(n.children); }
  }
  return flatten(roots).singleWhere((n) => n.name == name);
}

Future<void> chooseParent(WidgetTester t, String name) async {
  final selector = find.byType(CategorySelector);
  await waitFor(t, selector);
  await t.ensureVisible(selector);
  await tapVisible(t, selector);
  await t.pumpAndSettle();
  // Dropdown entries are lazily built. Do not apply .last to an empty finder.
  final menu = find.byType(Scrollable).hitTestable();
  await waitFor(t, menu);
  final scrollable = menu.last;
  // Start at the top so options above the current selection are reachable.
  await t.drag(scrollable, const Offset(0, 10000));
  await t.pumpAndSettle();
  final option = find.text(name).hitTestable();
  for (var i = 0; i < 150 && option.evaluate().isEmpty; i++) {
    await t.drag(scrollable, const Offset(0, -180));
    await t.pumpAndSettle();
  }
  expect(option, findsOneWidget, reason: 'Parent option not visible: $name');
  await tapVisible(t, option);
  await t.pumpAndSettle();
}

Future<Category> createUi(WidgetTester t, ProviderContainer c, String name,
    {String? parent}) async {
  await tapVisible(t, find.byTooltip('New category'));
  await waitFor(t, find.byType(CategoryFormScreen));
  await waitFor(t, find.byType(CategorySelector));
  await fillField(t, 0, name);
  FocusManager.instance.primaryFocus?.unfocus();
  if (parent != null) {
    await chooseParent(t, parent);
  }
  await t.scrollUntilVisible(find.text('Create category'), 180, scrollable: find.byType(Scrollable).last);
  await tapVisible(t, find.text('Create category'));
  await waitFor(t, find.byType(CustomScrollView));
  return readNamed(c, name);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('TC-ST-CAT-001 - Create three-level category tree', (t) async {
    final c = await startCat(t);
    final p = prefix('001');
    await openCategories(t);
    final a = await createUi(t, c, '$p-A');
    final b = await createUi(t, c, '$p-B', parent: a.name);
    final child = await createUi(t, c, '$p-C', parent: b.name);
    expect(a.parentId, isNull);
    expect(b.parentId, a.id);
    expect(child.parentId, b.id);
    expect([a,b,child].every((n) => n.type == CategoryType.expense), isTrue);
    final root = await readNamed(c, a.name);
    expect(root.children.single.id, b.id);
    expect(root.children.single.children.single.id, child.id);
    // ignore: avoid_print
    print('ST CAT fixture: $p');
  });

  testWidgets('TC-ST-CAT-002 - Move subtree to another parent', (t) async {
    final c = await startCat(t);
    final p = prefix('002');
    final a = await seed(c, '$p-A');
    final b = await seed(c, '$p-B', parent: a.id);
    final child = await seed(c, '$p-C', parent: b.id);
    final d = await seed(c, '$p-D');
    await openCategories(t);
    await openDetail(t, a.name);
    await openEdit(t);
    await chooseParent(t, d.name);
    await saveEdit(t);
    expect((await repo(c).getCategory(a.id)).parentId, d.id);
    expect((await repo(c).getCategory(b.id)).parentId, a.id);
    expect((await repo(c).getCategory(child.id)).parentId, b.id);
  });

  testWidgets('TC-ST-CAT-003 - Prevent category cycles', (t) async {
    final c = await startCat(t);
    final p = prefix('003');
    final a = await seed(c, '$p-A');
    final b = await seed(c, '$p-B', parent: a.id);
    final child = await seed(c, '$p-C', parent: b.id);
    final d = await seed(c, '$p-D');
    await openCategories(t);
    await openDetail(t, a.name);
    await openEdit(t);
    final selector = t.widget<CategorySelector>(find.byType(CategorySelector));
    final ids = selector.categories.map((n) => n.id);
    expect(ids, isNot(contains(a.id)));
    expect(ids, isNot(contains(b.id)));
    expect(ids, isNot(contains(child.id)));
    expect(ids, contains(d.id));
    await tapVisible(t, find.byType(CategorySelector));
    await t.pumpAndSettle();
    expect(find.text(b.name), findsNothing);
    expect(find.text(child.name), findsNothing);
    expect((await repo(c).getCategory(a.id)).parentId, isNull);
  });

  testWidgets('TC-ST-CAT-004 - Edit name, need type and icon', (t) async {
    final c = await startCat(t);
    final p = prefix('004');
    final a = await seed(c, p, icon: 'food');
    await openCategories(t);
    await openDetail(t, a.name);
    await openEdit(t);
    await fillField(t, 0, '$p-edited');
    FocusManager.instance.primaryFocus?.unfocus();
    final need = find.byWidgetPredicate((w) =>
        w is DropdownButtonFormField<CategoryNeedType?>);
    await t.scrollUntilVisible(need, 180, scrollable: find.byType(Scrollable).last);
    await tapVisible(t, need);
    await t.pumpAndSettle();
    await tapVisible(t, find.text('WANT').last);
    // Existing V1 form has no icon editor. Keep the expected icon change.
    // Save and verify the supported changes before asserting the missing control.
    await saveEdit(t);
    final updated = await repo(c).getCategory(a.id);
    expect(updated.name, '$p-edited');
    expect(updated.needType, CategoryNeedType.want);
    await openEdit(t);
    await t.scrollUntilVisible(find.text('food'), 180, scrollable: find.byType(Scrollable).last);
    await tapVisible(t, find.text('food'));
    await t.pumpAndSettle();
    expect(find.text('transport'), findsOneWidget,
        reason: 'FR-CAT-04: icon must be editable (DEF-CAT-001 candidate)');
    await tapVisible(t, find.text('transport'));
    await saveEdit(t);
    expect((await repo(c).getCategory(a.id)).icon, 'transport');
  });

  testWidgets('TC-ST-CAT-005 - Category type is immutable', (t) async {
    final c = await startCat(t);
    final a = await seed(c, prefix('005'));
    await openCategories(t);
    await openDetail(t, a.name);
    await openEdit(t);
    expect(find.text('Cannot be changed.'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is DropdownButtonFormField<CategoryType>), findsNothing);
    await t.scrollUntilVisible(find.text('Cancel'), 180, scrollable: find.byType(Scrollable).last);
    await tapVisible(t, find.text('Cancel'));
    final response = await stGet('/categories/${a.id}', c.read(appSessionProvider).token!);
    expect(response.statusCode, 200);
    expect(response.data['data']['category']['category_type'], 'EXPENSE');
  });

  testWidgets('TC-ST-CAT-006 - Deactivate category and preserve history', (t) async {
    final c = await startCat(t);
    final p = prefix('006');
    final category = await seed(c, p);
    final account = await c.read(accountsRepositoryProvider).createAccount({
      'account_name': p, 'account_type': 'REGULAR', 'initial_balance': '100000',
      'bank_name': 'ST Test Bank',
      'bank_account_number': DateTime.now().microsecondsSinceEpoch.toString(),
    });
    final txRepo = c.read(transactionsRepositoryProvider);
    final original = (await txRepo.createTransaction({
      'transaction_type': 'EXPENSE', 'account_id': account.id,
      'category_id': category.id, 'amount': '1000',
      'transaction_date': DateTime.now().toIso8601String().split('T').first,
      'note': p,
    })).transaction;
    await openCategories(t);
    await openDetail(t, category.name);
    await t.scrollUntilVisible(find.text('Deactivate'), 200,
        scrollable: find.byType(Scrollable).last);
    await tapVisible(t, find.text('Deactivate'));
    await waitFor(t, find.text('Deactivate category?'));
    await tapVisible(t, find.widgetWithText(FilledButton, 'Deactivate'));
    await waitFor(t, find.text('Reactivate'));
    final updated = await repo(c).getCategory(category.id);
    expect(updated.status, CategoryStatus.inactive);
    expect(updated.isAvailableForTransactions, isFalse);
    final historical = await txRepo.getTransaction(original.id);
    expect(historical.categoryId, category.id);
    expect(historical.accountId, original.accountId);
    expect(historical.amount, original.amount);
    expect(historical.status, original.status);
    expect(historical.note, p);
    await tapVisible(t, find.byTooltip('Back'));
    await openTransactionForm(t, c);
    await searchCategory(t, p);
    expect(find.text('No matching categories'), findsOneWidget);
    expect(find.byKey(ValueKey('category-node-${category.id}')), findsNothing);
    // ignore: avoid_print
    print('ST CAT fixture: $p; transaction id: ${original.id}');
  });

  testWidgets('TC-ST-CAT-007 - Reject category of wrong transaction type', (t) async {
    final c = await startCat(t);
    final p = prefix('007');
    final expense = await seed(c, '$p-expense');
    final income = await repo(c).createCategory({
      'category_name': '$p-income', 'category_type': 'INCOME',
    });
    await openTransactionForm(t, c);
    await tapVisible(t, find.text('Income'));
    await waitFor(t, find.text('Income Category'));
    await searchCategory(t, p);
    expect(find.byKey(ValueKey('category-node-${expense.id}')), findsNothing);
    await tapVisible(t, find.byKey(ValueKey('category-node-${income.id}')));
    await waitFor(t, find.text(income.name));
    expect(t.widget<HierarchicalCategorySelector>(
        find.byType(HierarchicalCategorySelector)).value, income.id);
    await tapVisible(t, find.text('Expense'));
    await waitFor(t, find.text('Expense Category'));
    expect(t.widget<HierarchicalCategorySelector>(
        find.byType(HierarchicalCategorySelector)).value, isNull);
    await searchCategory(t, p);
    expect(find.byKey(ValueKey('category-node-${income.id}')), findsNothing);
    await tapVisible(t, find.byKey(ValueKey('category-node-${expense.id}')));
    await waitFor(t, find.text(expense.name));
    expect(t.widget<HierarchicalCategorySelector>(
        find.byType(HierarchicalCategorySelector)).value, expense.id);
  });
}

Future<void> openTransactionForm(WidgetTester t, ProviderContainer c) async {
  c.invalidate(transactionLookupsProvider);
  await tapVisible(t, find.bySemanticsLabel('Transactions').hitTestable());
  await tapVisible(t, find.text('Add Transaction'));
  await waitFor(t, find.byKey(const Key('transaction-type-selector')));
  await waitFor(t, find.byType(HierarchicalCategorySelector));
}

Future<void> searchCategory(WidgetTester t, String query) async {
  final picker = find.byKey(const Key('transaction-category-selector'));
  await t.scrollUntilVisible(picker, 150, scrollable: find.byType(Scrollable).last);
  await tapVisible(t, picker);
  final search = find.byKey(const Key('category-search'));
  await waitFor(t, search);
  await t.enterText(search, query);
  FocusManager.instance.primaryFocus?.unfocus();
  await t.pumpAndSettle();
}
