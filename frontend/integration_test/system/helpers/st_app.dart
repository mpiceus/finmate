import 'package:finmate_app/app/app.dart';
import 'package:finmate_app/core/auth/app_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'st_config.dart';

Future<ProviderContainer> startStApp(WidgetTester tester) async {
  StConfig.validate();
  final container = ProviderContainer();
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });
  final session = container.read(appSessionProvider);
  // Test setup only: remove any stale device session before starting.
  await session.clear();
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container, child: const FinMateApp(),
  ));
  return container;
}
