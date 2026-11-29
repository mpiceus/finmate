import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/finmate_tokens.dart';
import '../../data/models/category.dart';

abstract final class CategoryIconResolver {
  static const _assets = <String, String>{
    'food': 'assets/images/category_food.svg',
    'transport': 'assets/images/category_transport.svg',
    'medicine': 'assets/images/category_medicine.svg',
    'groceries': 'assets/images/category_groceries.svg',
    'rent': 'assets/images/category_rent.svg',
    'gift': 'assets/images/category_gift.svg',
    'saving': 'assets/images/category_saving.svg',
    'entertainment': 'assets/images/category_entertainment.svg',
    'more': 'assets/images/category_more.svg',
  };

  static const _fullTileKeys = {
    'food',
    'transport',
    'medicine',
    'groceries',
    'gift',
    'saving',
    'entertainment',
  };

  static String? assetFor(String? key) =>
      key == null ? null : _assets[key.trim().toLowerCase()];

  static bool isFullTile(String? key) =>
      key != null && _fullTileKeys.contains(key.trim().toLowerCase());
}

class CategoryIconTile extends StatelessWidget {
  const CategoryIconTile({
    required this.category,
    this.selected = false,
    this.size,
    super.key,
  });
  final Category category;
  final bool selected;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final fullTile = CategoryIconResolver.isFullTile(category.icon);
    final asset = CategoryIconResolver.assetFor(category.icon);
    return Container(
      width: size,
      height: size,
      padding: fullTile ? EdgeInsets.zero : EdgeInsets.all((size ?? 92) * .25),
      decoration: BoxDecoration(
        color: selected ? FinMateColors.oceanBlue : const Color(0xFF6DB6FE),
        borderRadius: BorderRadius.circular((size ?? 92) * .25),
      ),
      clipBehavior: Clip.antiAlias,
      child: asset == null
          ? const Icon(
              Icons.sell_outlined,
              key: ValueKey('category-icon-fallback'),
              color: Colors.white,
              size: 34,
            )
          : SvgPicture.asset(asset, fit: BoxFit.contain),
    );
  }
}

class CategoryGridCard extends StatelessWidget {
  const CategoryGridCard({
    required this.category,
    required this.onOpen,
    required this.onDetails,
    super.key,
  });
  final Category category;
  final VoidCallback onOpen;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: category.name,
    child: InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onOpen,
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 1.08,
            child: CategoryIconTile(category: category),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  category.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(
                width: 28,
                height: 28,
                child: IconButton(
                  tooltip: 'View ${category.name} details',
                  padding: EdgeInsets.zero,
                  iconSize: 19,
                  onPressed: onDetails,
                  icon: const Icon(Icons.more_horiz),
                ),
              ),
            ],
          ),
          if (category.status == CategoryStatus.inactive)
            const _SmallStatus(text: 'Inactive')
          else if (!category.isAvailableForTransactions)
            const _SmallStatus(text: 'Unavailable'),
        ],
      ),
    ),
  );
}

class _SmallStatus extends StatelessWidget {
  const _SmallStatus({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 2),
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: FinMateColors.warning,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(text, style: const TextStyle(fontSize: 10)),
  );
}

class CategoryStatusChip extends StatelessWidget {
  const CategoryStatusChip({
    required this.label,
    required this.positive,
    super.key,
  });
  final String label;
  final bool positive;
  @override
  Widget build(BuildContext context) => Chip(
    avatar: Icon(
      positive ? Icons.check_circle_outline : Icons.error_outline,
      size: 18,
    ),
    label: Text(label),
    backgroundColor: positive
        ? FinMateColors.surfaceMint
        : FinMateColors.warning.withValues(alpha: .7),
    side: BorderSide.none,
  );
}

class CategorySelector extends StatelessWidget {
  const CategorySelector({
    required this.categories,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.enabled = true,
    super.key,
  });
  final List<Category> categories;
  final int? value;
  final ValueChanged<int?> onChanged;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final ids = categories.map((category) => category.id).toSet();
    final safeValue = ids.contains(value) ? value : null;
    return DropdownButtonFormField<int?>(
      key: ValueKey('category-selector-$safeValue-${categories.length}'),
      initialValue: safeValue,
      decoration: InputDecoration(
        labelText: 'Parent category',
        errorText: errorText,
      ),
      items: [
        const DropdownMenuItem<int?>(value: null, child: Text('No parent')),
        ...categories.map(
          (category) => DropdownMenuItem<int?>(
            value: category.id,
            child: Text(category.name, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
      onChanged: enabled ? onChanged : null,
    );
  }
}

class CategoryStateView extends StatelessWidget {
  const CategoryStateView({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 58, color: FinMateColors.oceanBlue),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          if (onAction != null) ...[
            const SizedBox(height: 20),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    ),
  );
}
