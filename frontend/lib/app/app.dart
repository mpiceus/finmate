import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/finmate_theme.dart';
import 'router.dart';

class FinMateApp extends ConsumerWidget {
  const FinMateApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'FinMate',
    debugShowCheckedModeBanner: false,
    theme: FinMateTheme.light(),
    darkTheme: FinMateTheme.dark(),
    routerConfig: ref.watch(routerProvider),
  );
}
