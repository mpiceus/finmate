import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/finmate_tokens.dart';
import '../../data/models/category.dart';

abstract final class CategoryIconResolver {
  // Names in DefaultCategoryService on origin/feature. The API provisions these
  // with icon=null, so their normalized names are the stable frontend lookup.
  static const _defaultMaterial = <String, IconData>{
    'an uong': Icons.restaurant,
    'di cho': Icons.shopping_cart,
    'an ngoai': Icons.restaurant,
    'ca phe do uong': Icons.local_cafe,
    'mua sam': Icons.shopping_bag,
    'quan ao': Icons.checkroom,
    'do gia dung': Icons.kitchen,
    'my pham': Icons.spa,
    'khac': Icons.category,
    'nha o': Icons.home,
    'tien thue nha': Icons.house,
    'dien': Icons.bolt,
    'nuoc': Icons.water_drop,
    'phi dich vu': Icons.receipt_long,
    'di lai': Icons.directions_bus,
    'taxi grab': Icons.local_taxi,
    'xe buyt': Icons.directions_bus,
    'tau xe': Icons.train,
    'phuong tien giao thong': Icons.directions_car,
    'xang xe': Icons.local_gas_station,
    'sua chua bao duong': Icons.build,
    'gui xe': Icons.local_parking,
    'dang kiem bao hiem xe': Icons.verified_user,
    'giai tri': Icons.sports_esports,
    'xem phim': Icons.movie,
    'du lich': Icons.flight,
    'tro choi': Icons.sports_esports,
    'so thich': Icons.palette,
    'lien lac may tinh': Icons.devices,
    'dien thoai': Icons.smartphone,
    'internet': Icons.wifi,
    'phan mem dich vu so': Icons.apps,
    'thiet bi': Icons.devices_other,
    'suc khoe': Icons.medical_services,
    'kham chua benh': Icons.local_hospital,
    'thuoc': Icons.medication,
    'cham soc suc khoe': Icons.health_and_safety,
    'giao duc': Icons.school,
    'hoc phi': Icons.menu_book,
    'sach tai lieu': Icons.auto_stories,
    'khoa hoc': Icons.cast_for_education,
    'tai chinh': Icons.account_balance,
    'phi ngan hang': Icons.account_balance,
    'lai vay': Icons.percent,
    'bao hiem': Icons.shield,
    'dau tu dong tien ra': Icons.trending_up,
    'chi phi khac': Icons.category,
    'thu nhap': Icons.payments,
    'luong': Icons.payments,
    'thuong': Icons.emoji_events,
    'lam them': Icons.work,
    'kinh doanh': Icons.storefront,
    'qua tang': Icons.card_giftcard,
    'lai tiet kiem': Icons.savings,
    'loi nhuan dau tu': Icons.trending_up,
    'thu nhap khac': Icons.payments,
  };
  // API `icon` is a nullable string. Known legacy keys retain their SVG artwork;
  // all other categories use semantic Material icons based on key or name.
  static IconData materialFor(Category category) =>
      (category.icon == null
          ? null
          : _materialForKey(_normalize(category.icon!))) ??
      _materialForKey(_normalize(category.name)) ??
      Icons.sell_outlined;

  static IconData? _materialForKey(String key) {
    if (_defaultMaterial[key] case final icon?) return icon;
    if (_matches(key, ['food', 'an uong', 'restaurant', 'dining'])) {
      return Icons.restaurant;
    }
    if (_matches(key, ['shopping', 'mua sam', 'groceries', 'tap hoa'])) {
      return Icons.shopping_bag;
    }
    if (_matches(key, ['transport', 'di chuyen', 'xe', 'car'])) {
      return Icons.directions_car;
    }
    if (_matches(key, ['housing', 'rent', 'nha', 'home'])) return Icons.home;
    if (_matches(key, ['education', 'giao duc', 'hoc'])) return Icons.school;
    if (_matches(key, ['health', 'medicine', 'y te', 'suc khoe'])) {
      return Icons.medical_services;
    }
    if (_matches(key, ['entertainment', 'giai tri', 'movie'])) {
      return Icons.movie;
    }
    if (_matches(key, ['income', 'thu nhap', 'salary', 'luong'])) {
      return Icons.payments;
    }
    if (_matches(key, ['saving', 'savings', 'tiet kiem'])) return Icons.savings;
    if (_matches(key, ['utilities', 'dien', 'nuoc', 'bill'])) return Icons.bolt;
    return null;
  }

  static bool _matches(String key, List<String> values) =>
      values.any((value) => key == value || key.startsWith('$value '));

  static String _normalize(String value) {
    const accented =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
    const plain =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
    var normalized = value.toLowerCase().trim();
    for (var i = 0; i < accented.length; i++) {
      normalized = normalized.replaceAll(accented[i], plain[i]);
    }
    return normalized.replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();
  }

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
          ? Icon(
              CategoryIconResolver.materialFor(category),
              key: ValueKey('category-icon-fallback'),
              color: Colors.white,
              size: (size ?? 92) * .37,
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
