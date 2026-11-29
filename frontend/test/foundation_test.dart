import 'package:finmate_app/app/app.dart';
import 'package:finmate_app/core/auth/app_session.dart';
import 'package:finmate_app/core/auth/token_storage.dart';
import 'package:finmate_app/core/config/app_config.dart';
import 'package:finmate_app/features/auth/presentation/auth_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('default API URL targets deployed v1', () {
    expect(
      AppConfig.apiBaseUrl,
      'https://finmate-backend-sv9v.onrender.com/api/v1',
    );
  });

  testWidgets('Welcome uses dark status icons on mint background', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));
    final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
    );
    expect(region.value.statusBarIconBrightness, Brightness.dark);
    expect(region.value.statusBarColor, const Color(0xFFF1FFF3));
  });

  for (final size in [
    const Size(360, 800),
    const Size(393, 852),
    const Size(412, 917),
  ]) {
    testWidgets('auth flow fits ${size.width}x${size.height}', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [tokenStorageProvider.overrideWithValue(_MemoryStorage())],
          child: const FinMateApp(),
        ),
      );
      expect(find.text('FinMate'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('FinMate'), findsOneWidget);
      expect(find.text('Your finance partner'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Log In'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome'), findsOneWidget);
      expect(find.text('Username Or Email'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('authenticated shell has five destinations', (tester) async {
    final storage = _MemoryStorage()..token = 'token';
    final session = AppSession(storage);
    await session.restore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appSessionProvider.overrideWithValue(session)],
        child: const FinMateApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    for (final label in const [
      'Home',
      'Analytics',
      'Transactions',
      'Categories',
      'Profile',
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
  });
}

class _MemoryStorage implements TokenStorage {
  String? token;
  @override
  Future<void> clear() async => token = null;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String value) async => token = value;
}
