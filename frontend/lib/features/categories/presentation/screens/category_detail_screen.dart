import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../data/models/category.dart';
import '../providers/categories_controller.dart';
import '../widgets/category_widgets.dart';

class CategoryDetailScreen extends ConsumerWidget {
  const CategoryDetailScreen({required this.categoryId, super.key});
  final int categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(categoryDetailProvider(categoryId));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Category Details'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      body: FinMateContentSurface(
        child: detail.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => CategoryStateView(
            icon: error is ClientApiException && error.statusCode == 404
                ? Icons.search_off_outlined
                : Icons.cloud_off_outlined,
            title: error is ClientApiException && error.statusCode == 404
                ? 'Category not found'
                : 'Couldn’t load category',
            message: error is ApiException
                ? error.message
                : 'Please try again.',
            actionLabel: 'Retry',
            onAction: () => ref.invalidate(categoryDetailProvider(categoryId)),
          ),
          data: (category) => _DetailContent(category: category),
        ),
      ),
    );
  }
}

class _DetailContent extends ConsumerWidget {
  const _DetailContent({required this.category});
  final Category category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(categoryTreeProvider(category.type));
    final treeValue = tree.asData?.value;
    final treeCategory = treeValue == null
        ? null
        : _findCategory(treeValue, category.id);
    final parent = category.parentId == null || treeValue == null
        ? null
        : _findCategory(treeValue, category.parentId!);
    final children = treeCategory?.children ?? const <Category>[];
    final mutation = ref.watch(categoryMutationProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
      children: [
        Align(child: CategoryIconTile(category: category, size: 104)),
        const SizedBox(height: 14),
        Text(
          category.name,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            CategoryStatusChip(
              label: category.status.wireValue,
              positive: category.isActive,
            ),
            CategoryStatusChip(
              label: category.isAvailableForTransactions
                  ? 'Available'
                  : 'Unavailable',
              positive: category.isAvailableForTransactions,
            ),
          ],
        ),
        const SizedBox(height: 24),
        _InfoRow(label: 'Type', value: category.type.wireValue),
        _InfoRow(label: 'Parent', value: parent?.name ?? 'No parent'),
        if (category.type == CategoryType.expense)
          _InfoRow(
            label: 'Need type',
            value: category.needType?.wireValue ?? 'Not set',
          ),
        _InfoRow(
          label: 'Icon key',
          value: category.icon ?? 'Generic category icon',
        ),
        if (children.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text('Subcategories', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...children.map(
            (child) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: SizedBox(
                width: 44,
                height: 44,
                child: CategoryIconTile(category: child, size: 44),
              ),
              title: Text(child.name),
              subtitle: Text(
                child.isAvailableForTransactions ? 'Available' : 'Unavailable',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/categories/${child.id}'),
            ),
          ),
        ],
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: mutation.isSubmitting
              ? null
              : () => context.push(
                  Uri(
                    path: '/categories/new',
                    queryParameters: {
                      'type': category.type.wireValue,
                      'parentId': category.id.toString(),
                    },
                  ).toString(),
                ),
          icon: const Icon(Icons.add),
          label: const Text('Add Subcategory'),
        ),
        if (mutation.error != null) ...[
          const SizedBox(height: 14),
          Text(
            mutation.isOutcomeUnknown
                ? 'The result is unknown. Refresh the category before trying again.'
                : mutation.error is ApiException
                ? (mutation.error! as ApiException).message
                : 'The request could not be completed.',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 18),
        FilledButton(
          onPressed: mutation.isSubmitting
              ? null
              : () => context.push('/categories/${category.id}/edit'),
          child: const Text('Edit category'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: mutation.isSubmitting
              ? null
              : category.isActive
              ? () => _confirmDeactivate(
                  context,
                  ref,
                  category,
                  children.isNotEmpty,
                )
              : () => _reactivate(context, ref, category),
          child: Text(category.isActive ? 'Deactivate' : 'Reactivate'),
        ),
      ],
    );
  }

  Future<void> _confirmDeactivate(
    BuildContext context,
    WidgetRef ref,
    Category category,
    bool hasChildren,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Deactivate category?'),
        content: Text(
          hasChildren
              ? 'Its children keep their status, but may become unavailable for new transactions.'
              : 'Existing transaction history will be preserved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final success = await ref
        .read(categoryMutationProvider.notifier)
        .deactivate(category);
    if (!context.mounted) return;
    if (success) ref.invalidate(categoryDetailProvider(category.id));
  }

  Future<void> _reactivate(
    BuildContext context,
    WidgetRef ref,
    Category category,
  ) async {
    final result = await ref
        .read(categoryMutationProvider.notifier)
        .reactivate(category);
    if (!context.mounted) return;
    if (result != null) ref.invalidate(categoryDetailProvider(category.id));
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 105,
          child: Text(
            label,
            style: const TextStyle(color: FinMateColors.textMuted),
          ),
        ),
        Expanded(child: Text(value, textAlign: TextAlign.end)),
      ],
    ),
  );
}

Category? _findCategory(List<Category> categories, int id) {
  for (final category in categories) {
    if (category.id == id) return category;
    final child = _findCategory(category.children, id);
    if (child != null) return child;
  }
  return null;
}
