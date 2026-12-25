import 'package:finmate_app/features/auth/presentation/auth_controller.dart';
import 'package:finmate_app/features/auth/presentation/auth_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class SpyAuthController extends AuthController {
  SpyAuthController({this.loading = false});
  final bool loading;
  int calls = 0;
  @override
  AuthFormState build() => AuthFormState(isLoading: loading);
  @override
  Future<bool> login(String email, String password) async {
    calls++;
    return false;
  }
  @override
  Future<bool> register({required String fullName, required String email,
    required String password, required String passwordConfirmation}) async {
    calls++;
    return false;
  }
}

Future<void> mount(WidgetTester tester, SpyAuthController spy, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(412, 1100));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    overrides: [authControllerProvider.overrideWith(() => spy)],
    child: MaterialApp(home: screen),
  ));
  await tester.pump();
}

Future<void> fill(WidgetTester tester, List<String> values) async {
  for (var i = 0; i < values.length; i++) {
    final field = find.byType(TextFormField).at(i);
    await tester.ensureVisible(field);
    await tester.enterText(field, values[i]);
  }
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump();
}

Future<void> submit(WidgetTester tester, String label) async {
  final button = find.widgetWithText(FilledButton, label);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pump();
}

void main() {
  final registration = [
    ('023', '', 'a@example.com', 'Abc12345', 'Abc12345', 'Full name is required'),
    ('024', 'An', 'abc', 'Abc12345', 'Abc12345', 'Please enter a valid email'),
    ('025', 'An', 'a@example.com', 'Abc1234', 'Abc1234', 'Password must be at least 8 characters'),
    ('026', 'An', 'a@example.com', 'Abc12345', 'Abc12345', ''),
    ('027', 'An', 'a@example.com', 'Abc12345', 'Abc12346', 'Passwords do not match'),
  ];
  for (final (id, name, email, password, confirmation, error) in registration) {
    testWidgets('TC-UT-AUT-$id registration validation', (tester) async {
      final spy = SpyAuthController();
      await mount(tester, spy, const RegistrationScreen());
      await fill(tester, [name, email, password, confirmation]);
      await submit(tester, 'Sign Up');
      if (error.isEmpty) {
        expect(spy.calls, 1);
        expect(find.text('Password must be at least 8 characters'), findsNothing);
      } else {
        expect(find.text(error), findsOneWidget);
        expect(spy.calls, 0);
      }
    });
  }
  for (final (id, email, password, error) in [
    ('028', '', 'Abc12345', 'Please enter a valid email'),
    ('029', 'a@example.com', '', 'Password is required'),
  ]) {
    testWidgets('TC-UT-AUT-$id login validation', (tester) async {
      final spy = SpyAuthController();
      await mount(tester, spy, const LoginScreen());
      await fill(tester, [email, password]);
      await submit(tester, 'Log In');
      expect(find.text(error), findsOneWidget);
      expect(spy.calls, 0);
    });
  }
  testWidgets('TC-UT-AUT-030 loading disables login submit', (tester) async {
    final spy = SpyAuthController(loading: true);
    await mount(tester, spy, const LoginScreen());
    await fill(tester, ['a@example.com', 'Abc12345']);
    final button = find.ancestor(of: find.byType(CircularProgressIndicator),
      matching: find.byType(FilledButton));
    expect(button, findsOneWidget);
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.tap(button);
    await tester.pump();
    expect(spy.calls, 0);
  });
}
