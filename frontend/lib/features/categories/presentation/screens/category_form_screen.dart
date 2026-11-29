import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../data/models/category.dart';
import '../providers/categories_controller.dart';
import '../widgets/category_widgets.dart';

class EditCategoryScreen extends ConsumerWidget {
  const EditCategoryScreen({required this.categoryId, super.key});
  final int categoryId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(categoryDetailProvider(categoryId));
    return detail.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Edit Category')),
        body: CategoryStateView(
          icon: Icons.cloud_off_outlined,
          title: 'Couldn’t load category',
          message: error is ApiException ? error.message : 'Please try again.',
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(categoryDetailProvider(categoryId)),
        ),
      ),
      data: (category) => CategoryFormScreen(category: category),
    );
  }
}

class CategoryFormScreen extends ConsumerStatefulWidget {
  const CategoryFormScreen({
    this.category,
    this.initialType = CategoryType.expense,
    this.initialParentId,
    super.key,
  });
  final Category? category;
  final CategoryType initialType;
  final int? initialParentId;
  @override
  ConsumerState<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends ConsumerState<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  bool _initialized = false;

  bool get isEdit => widget.category != null;
  bool get isSubcategoryCreate => !isEdit && widget.initialParentId != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    Future.microtask(() {
      final controller = ref.read(categoryMutationProvider.notifier);
      if (widget.category case final category?) {
        controller.startEdit(category);
      } else {
        controller.startCreate(
          type: widget.initialType,
          parentId: widget.initialParentId,
        );
      }
      if (mounted) setState(() => _initialized = true);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mutation = ref.watch(categoryMutationProvider);
    final draft = mutation.draft;
    final tree = ref.watch(categoryTreeProvider(draft.type));
    final treeValue = tree.asData?.value;
    final all = treeValue == null ? const <Category>[] : _flatten(treeValue);
    final currentTreeCategory = widget.category == null || treeValue == null
        ? null
        : _find(treeValue, widget.category!.id);
    final excluded = currentTreeCategory == null
        ? <int>{}
        : {currentTreeCategory.id, ...descendantIds(currentTreeCategory)};
    final parents = all
        .where((category) => !excluded.contains(category.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEdit
              ? 'Edit Category'
              : isSubcategoryCreate
              ? 'Add Subcategory'
              : 'New Category',
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      resizeToAvoidBottomInset: true,
      body: FinMateContentSurface(
        child: !_initialized
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(
                    20,
                    26,
                    20,
                    MediaQuery.viewInsetsOf(context).bottom + 32,
                  ),
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x140D47A1),
                            blurRadius: 18,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            isEdit
                                ? 'Edit Category'
                                : isSubcategoryCreate
                                ? 'Add Subcategory'
                                : 'New Category',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 22),
                          TextFormField(
                            controller: _nameController,
                            maxLength: 100,
                            decoration: InputDecoration(
                              labelText: 'Category name',
                              errorText: mutation
                                  .validationErrors['category_name']
                                  ?.firstOrNull,
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Category name is required.'
                                : null,
                            onChanged: (value) =>
                                _update(draft.copyWith(name: value)),
                          ),
                          const SizedBox(height: 16),
                          if (isEdit || isSubcategoryCreate)
                            InputDecorator(
                              decoration: InputDecoration(
                                labelText: 'Category type',
                                helperText: isSubcategoryCreate
                                    ? 'Inherited from the parent category.'
                                    : 'Cannot be changed.',
                              ),
                              child: Text(draft.type.wireValue),
                            )
                          else
                            DropdownButtonFormField<CategoryType>(
                              key: ValueKey(
                                'category-type-${draft.type.wireValue}',
                              ),
                              initialValue: draft.type,
                              decoration: const InputDecoration(
                                labelText: 'Category type',
                              ),
                              items: CategoryType.values
                                  .map(
                                    (type) => DropdownMenuItem(
                                      value: type,
                                      child: Text(type.wireValue),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (type) {
                                if (type == null) return;
                                _update(
                                  draft.copyWith(
                                    type: type,
                                    clearNeedType: type == CategoryType.income,
                                    clearParent: true,
                                  ),
                                );
                                ref.invalidate(categoryTreeProvider(type));
                              },
                            ),
                          const SizedBox(height: 16),
                          tree.isLoading
                              ? const LinearProgressIndicator()
                              : CategorySelector(
                                  categories: parents,
                                  value: draft.parentId,
                                  errorText: mutation
                                      .validationErrors['parent_category_id']
                                      ?.firstOrNull,
                                  onChanged: (id) => _update(
                                    id == null
                                        ? draft.copyWith(clearParent: true)
                                        : draft.copyWith(parentId: id),
                                  ),
                                ),
                          if (draft.type == CategoryType.expense) ...[
                            const SizedBox(height: 16),
                            DropdownButtonFormField<CategoryNeedType?>(
                              key: ValueKey(
                                'need-type-${draft.needType?.wireValue}',
                              ),
                              initialValue: draft.needType,
                              decoration: InputDecoration(
                                labelText: 'Need type',
                                errorText: mutation
                                    .validationErrors['need_type']
                                    ?.firstOrNull,
                              ),
                              items: [
                                const DropdownMenuItem<CategoryNeedType?>(
                                  value: null,
                                  child: Text('Not set'),
                                ),
                                ...CategoryNeedType.values.map(
                                  (need) => DropdownMenuItem<CategoryNeedType?>(
                                    value: need,
                                    child: Text(need.wireValue),
                                  ),
                                ),
                              ],
                              onChanged: (need) => _update(
                                need == null
                                    ? draft.copyWith(clearNeedType: true)
                                    : draft.copyWith(needType: need),
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Icon',
                              helperText: 'Unknown or empty keys use a neutral category icon.',
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 42,
                                  height: 42,
                                  child: CategoryIconTile(
                                    category:
                                        widget.category ?? _preview(draft),
                                    size: 42,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    draft.icon ?? 'Generic category icon',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (mutation.error != null) ...[
                            const SizedBox(height: 18),
                            Text(
                              mutation.isOutcomeUnknown
                                  ? 'The result is unknown. Check the category list before submitting again.'
                                  : mutation.error is ApiException
                                  ? (mutation.error! as ApiException).message
                                  : 'The request could not be completed.',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                          const SizedBox(height: 26),
                          FilledButton(
                            onPressed: mutation.isSubmitting ? null : _submit,
                            child: mutation.isSubmitting
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    isEdit ? 'Save changes' : 'Create category',
                                  ),
                          ),
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: mutation.isSubmitting
                                ? null
                                : () => context.pop(),
                            child: const Text('Cancel'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  void _update(CategoryDraft draft) =>
      ref.read(categoryMutationProvider.notifier).updateDraft(draft);

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = ref.read(categoryMutationProvider.notifier);
    final result = isEdit
        ? await controller.edit(widget.category!)
        : await controller.create();
    if (result != null && mounted) context.pop(result);
  }
}

List<Category> _flatten(List<Category> categories) => [
  for (final category in categories) ...[
    category,
    ..._flatten(category.children),
  ],
];

Category? _find(List<Category> categories, int id) {
  for (final category in categories) {
    if (category.id == id) return category;
    final found = _find(category.children, id);
    if (found != null) return found;
  }
  return null;
}

Category _preview(CategoryDraft draft) => Category(
  id: -1,
  name: draft.name,
  type: draft.type,
  icon: draft.icon,
  needType: draft.needType,
  status: CategoryStatus.active,
  parentId: draft.parentId,
  isAvailableForTransactions: true,
);
