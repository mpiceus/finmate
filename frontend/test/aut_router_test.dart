import 'package:finmate_app/app/router.dart';
import 'package:finmate_app/core/auth/app_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'aut_logic_test.dart' show MemoryStorage;

void main() {
  for (final authenticated in [true, false]) {
    testWidgets('TC-IT-AUT-${authenticated ? '090' : '091'} session route guard', (t) async {
      final storage = MemoryStorage()..token = authenticated ? 'A' : null;
      final c = ProviderContainer(overrides:[tokenStorageProvider.overrideWithValue(storage)]);
      addTearDown(c.dispose);
      final session = c.read(appSessionProvider);
      await session.restore();
      final router = c.read(routerProvider);
      addTearDown(router.dispose);
      await t.binding.setSurfaceSize(const Size(412, 1100));
      addTearDown(() => t.binding.setSurfaceSize(null));
      router.go(authenticated ? '/welcome' : '/profile/about');
      await t.pumpWidget(UncontrolledProviderScope(container:c,
        child: MaterialApp.router(routerConfig:router)));
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(router.routeInformationProvider.value.uri.path, authenticated ? '/home' : '/welcome');
      expect(session.isAuthenticated, authenticated);
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
}
