import 'package:finmate_app/features/auth/presentation/auth_controller.dart';
import 'package:finmate_app/features/auth/presentation/auth_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

class SpyAuthController extends AuthController {
  int calls = 0;

  @override
  AuthFormState build() => AuthFormState();

  @override
  Future<bool> login(String email, String password) async {
    calls++;
    return false;
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('TC-UT-AUT-029 - Empty password', (tester) async {
    final spy = SpyAuthController();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(() => spy),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.pumpAndSettle();
    await Future<void>.delayed(const Duration(seconds: 3));

    final email = find.byType(TextFormField).first;
    await tester.ensureVisible(email);
    await tester.tap(email);
    await tester.enterText(email, 'a@example.com');
    await tester.pumpAndSettle();

    await Future<void>.delayed(const Duration(seconds: 2));

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    final button = find.widgetWithText(FilledButton, 'Log In');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.text('Password is required'), findsOneWidget);
    expect(spy.calls, 0);

    await Future<void>.delayed(const Duration(seconds: 5));
  });
}
