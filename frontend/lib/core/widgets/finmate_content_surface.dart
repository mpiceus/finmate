import 'package:flutter/material.dart';

import '../theme/finmate_tokens.dart';

class FinMateContentSurface extends StatelessWidget {
  const FinMateContentSurface({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).brightness == Brightness.light
        ? FinMateColors.surfaceMint
        : FinMateColors.darkSurface,
    borderRadius: const BorderRadius.vertical(
      top: Radius.circular(FinMateRadii.sheet),
    ),
    clipBehavior: Clip.antiAlias,
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: FinMateLayout.maxContentWidth,
        ),
        child: child,
      ),
    ),
  );
}
