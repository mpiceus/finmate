import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/finmate_tokens.dart';

class FinMateBottomNavigation extends StatelessWidget {
  const FinMateBottomNavigation({
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _assets = [
    'assets/images/accounts_figma_7.svg',
    'assets/images/accounts_figma_3.svg',
    'assets/images/accounts_figma_10.svg',
    'assets/images/accounts_figma_8.svg',
    'assets/images/accounts_figma_5.svg',
  ];
  static const _labels = [
    'Home',
    'Analytics',
    'Transactions',
    'Categories',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) => Material(
    color: FinMateColors.lighterBlue,
    borderRadius: const BorderRadius.vertical(top: Radius.circular(42)),
    clipBehavior: Clip.antiAlias,
    child: SafeArea(
      top: false,
      child: SizedBox(
        height: 83,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(_assets.length, (index) {
            final selected = index == selectedIndex;
            return Semantics(
              button: true,
              selected: selected,
              label: _labels[index],
              child: InkResponse(
                onTap: () => onSelected(index),
                radius: 32,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 58,
                  height: 54,
                  decoration: BoxDecoration(
                    color: selected
                        ? FinMateColors.primaryBlue.withValues(alpha: .55)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  alignment: Alignment.center,
                  child: SvgPicture.asset(
                    _assets[index],
                    width: index == 4 ? 25 : 31,
                    height: 31,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    ),
  );
}
