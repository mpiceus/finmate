import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/finmate_content_surface.dart';
import '../../data/categories_repository.dart';
import '../../data/models/category.dart';
import '../providers/categories_controller.dart';
import '../widgets/category_widgets.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});
  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(categoriesControllerProvider.notifier).load(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(categoriesControllerProvider);
    final controller = ref.read(categoriesControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: 'New category',
            onPressed: () => _openCreate(context, state.type),
            icon: const Icon(Icons.add_circle, size: 28),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 14),
            child: Column(
              children: [
                SegmentedButton<CategoryType>(
                  segments: const [
                    ButtonSegment(
                      value: CategoryType.expense,
                      label: Text('Expense'),
                    ),
                    ButtonSegment(
                      value: CategoryType.income,
                      label: Text('Income'),
                    ),
                  ],
                  selected: {state.type},
                  onSelectionChanged: (value) =>
                      controller.changeType(value.single),
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity(horizontal: -1, vertical: -1),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: CategoriesStatusFilter.values
                      .map(
                        (filter) => ChoiceChip(
                          label: Text(switch (filter) {
                            CategoriesStatusFilter.all => 'All',
                            CategoriesStatusFilter.active => 'Active',
                            CategoriesStatusFilter.inactive => 'Inactive',
                          }),
                          selected: state.statusFilter == filter,
                          onSelected: (_) => controller.changeStatus(filter),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          Expanded(
            child: FinMateContentSurface(
              child: switch (state.status) {
                CategoriesLoadStatus.initial || CategoriesLoadStatus.loading =>
                  const Center(child: CircularProgressIndicator()),
                CategoriesLoadStatus.empty => CategoryStateView(
                  icon: Icons.category_outlined,
                  title: 'No categories',
                  message: 'There are no categories for the selected filters.',
                  actionLabel: 'Create category',
                  onAction: () => _openCreate(context, state.type),
                ),
                CategoriesLoadStatus.error => CategoryStateView(
                  icon: Icons.cloud_off_outlined,
                  title: 'Couldn’t load categories',
                  message: 'Check your connection and try again.',
                  actionLabel: 'Retry',
                  onAction: controller.load,
                ),
                CategoriesLoadStatus.success => _CategoryGrid(state: state),
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openCreate(BuildContext context, CategoryType type) {
    context.push('/categories/new?type=${type.wireValue}');
  }
}

class _CategoryGrid extends ConsumerWidget {
  const _CategoryGrid({required this.state});
  final CategoriesState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(categoriesControllerProvider.notifier);
    final currentParent = state.path.isEmpty ? null : state.path.last;
    return LayoutBuilder(
      builder: (context, constraints) {
        return CustomScrollView(
          key: PageStorageKey(
            'categories-${state.type.wireValue}-${state.statusFilter.name}-${currentParent?.id ?? 'root'}',
          ),
          primary: true,
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TextButton(
                      onPressed: state.path.isEmpty
                          ? null
                          : () => controller.goToDepth(0),
                      child: Text(
                        state.type == CategoryType.expense
                            ? 'Expense'
                            : 'Income',
                      ),
                    ),
                    for (var i = 0; i < state.path.length; i++) ...[
                      const Icon(Icons.chevron_right, size: 18),
                      TextButton(
                        onPressed: i == state.path.length - 1
                            ? null
                            : () => controller.goToDepth(i + 1),
                        child: Text(state.path[i].name),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
                child: FilledButton.icon(
                  key: const ValueKey('category-create-action'),
                  onPressed: () {
                    final query = <String, String>{
                      'type': state.type.wireValue,
                      if (currentParent != null)
                        'parentId': currentParent.id.toString(),
                    };
                    context.push(
                      Uri(
                        path: '/categories/new',
                        queryParameters: query,
                      ).toString(),
                    );
                  },
                  icon: const Icon(Icons.add, size: 21),
                  label: Text(
                    currentParent == null ? 'New Category' : 'Add Subcategory',
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ),
            ),
            if (state.visibleCategories.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: CategoryStateView(
                  icon: Icons.account_tree_outlined,
                  title: 'No subcategories',
                  message:
                      'This category has no children for the selected filter.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 48),
                sliver: SliverGrid.builder(
                  itemCount: state.visibleCategories.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 20,
                    childAspectRatio: .72,
                  ),
                  itemBuilder: (context, index) {
                    final category = state.visibleCategories[index];
                    return CategoryGridCard(
                      category: category,
                      onOpen: category.children.isEmpty
                          ? () => context.push('/categories/${category.id}')
                          : () => controller.openChildren(category),
                      onDetails: () =>
                          context.push('/categories/${category.id}'),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
