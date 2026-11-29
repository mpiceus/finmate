import 'package:flutter/material.dart';

import '../../../../core/theme/finmate_tokens.dart';
import '../../data/models/category.dart';
import 'category_widgets.dart';

class HierarchicalCategorySelector extends StatelessWidget {
  const HierarchicalCategorySelector({
    required this.categories,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.label = 'Category',
    super.key,
  });
  final List<Category> categories;
  final int? value;
  final ValueChanged<int?> onChanged;
  final String? errorText;
  final String label;

  @override
  Widget build(BuildContext context) {
    final flat = _flatten(categories);
    final selected = flat.where((c) => c.id == value).firstOrNull;
    return InkWell(
      key: const Key('transaction-category-selector'),
      borderRadius: BorderRadius.circular(18),
      onTap: () async {
        final result = await showModalBottomSheet<int>(
          context: context,
          isScrollControlled: true,
          backgroundColor: FinMateColors.surfaceMint,
          builder: (_) =>
              _CategoryPicker(categories: categories, selected: value),
        );
        if (result != null) onChanged(result);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          hintText: 'Select a category',
          errorText: errorText,
          suffixIcon: const Icon(Icons.keyboard_arrow_down),
        ),
        child: Text(
          selected == null ? 'Select a category' : _breadcrumb(selected, flat),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: selected == null
              ? TextStyle(color: Colors.grey.shade600)
              : null,
        ),
      ),
    );
  }
}

class _CategoryPicker extends StatefulWidget {
  const _CategoryPicker({required this.categories, required this.selected});
  final List<Category> categories;
  final int? selected;
  @override
  State<_CategoryPicker> createState() => _CategoryPickerState();
}

class _CategoryPickerState extends State<_CategoryPicker> {
  final _search = TextEditingController();
  final Set<int> _expanded = {};
  String _query = '';
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final roots = widget.categories.where((c) => c.parentId == null).toList();
    final visibleRoots = _query.isEmpty
        ? roots
        : roots.where((root) => _matchesTree(root, _query)).toList();
    return SafeArea(
      child: FractionallySizedBox(
        heightFactor: .82,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Choose Category',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                key: const Key('category-search'),
                controller: _search,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Search categories',
                ),
                onChanged: (v) =>
                    setState(() => _query = v.trim().toLowerCase()),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: visibleRoots.isEmpty
                  ? const Center(child: Text('No matching categories'))
                  : ListView(
                      children: [
                        for (final root in visibleRoots) ..._node(root, 0),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _node(Category category, int depth) {
    final matches = _query.isNotEmpty;
    final expanded = matches || _expanded.contains(category.id);
    final children = category.children
        .where((c) => _query.isEmpty || _matchesTree(c, _query))
        .toList();
    return [
      Padding(
        padding: EdgeInsets.only(left: 12.0 + depth * 18, right: 12),
        child: Semantics(
          button: true,
          expanded: children.isEmpty ? null : expanded,
          hint: children.isEmpty
              ? 'Select category'
              : 'Expand or collapse subcategories',
          child: ListTile(
            key: Key('category-node-${category.id}'),
            minTileHeight: 56,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            leading: CategoryIconTile(category: category, size: 40),
            title: Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: children.isEmpty
                ? null
                : IconButton(
                    key: Key('category-expand-${category.id}'),
                    tooltip: expanded
                        ? 'Collapse subcategories'
                        : 'Expand subcategories',
                    icon: Icon(
                      expanded ? Icons.expand_less : Icons.expand_more,
                    ),
                    onPressed: () => setState(
                      () => expanded
                          ? _expanded.remove(category.id)
                          : _expanded.add(category.id),
                    ),
                  ),
            onTap: children.isEmpty
                ? () => Navigator.pop(context, category.id)
                : () => setState(
                    () => expanded
                        ? _expanded.remove(category.id)
                        : _expanded.add(category.id),
                  ),
          ),
        ),
      ),
      if (expanded && children.isNotEmpty)
        Padding(
          padding: EdgeInsets.only(left: 30.0 + depth * 18, right: 12),
          child: ListTile(
            key: Key('category-use-${category.id}'),
            leading: const Icon(Icons.check_circle_outline),
            title: Text('Use ${category.name}'),
            onTap: () => Navigator.pop(context, category.id),
          ),
        ),
      if (expanded)
        for (final child in children) ..._node(child, depth + 1),
    ];
  }
}

List<Category> _flatten(List<Category> items) {
  final result = <Category>[];
  for (final item in items) {
    result.add(item);
    result.addAll(_flatten(item.children));
  }
  return result;
}

bool _matchesTree(Category item, String query) =>
    item.name.toLowerCase().contains(query) ||
    item.children.any((c) => _matchesTree(c, query));
String _breadcrumb(Category item, List<Category> all) {
  final names = <String>[item.name];
  var parent = item.parentId;
  while (parent != null) {
    final match = all.where((c) => c.id == parent).firstOrNull;
    if (match == null) break;
    names.insert(0, match.name);
    parent = match.parentId;
  }
  return names.join(' > ');
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
