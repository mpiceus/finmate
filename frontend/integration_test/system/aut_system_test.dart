import 'package:finmate_app/core/auth/app_session.dart';
import 'package:finmate_app/features/auth/presentation/auth_screens.dart';
import 'package:finmate_app/features/home/presentation/screens/home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:finmate_app/core/config/app_config.dart';
import 'package:finmate_app/features/auth/presentation/auth_controller.dart';
import 'package:finmate_app/features/profile/presentation/screens/profile_screens.dart';
import 'package:integration_test/integration_test.dart';
import 'helpers/st_app.dart';
import 'helpers/st_config.dart';
import 'helpers/st_ui.dart';
import 'helpers/st_auth.dart';
import 'helpers/st_api.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('TC-ST-AUT-003 - Login A through real API', (t) async {
    final c = await startStApp(t);
    await login(t, StConfig.emailA, StConfig.passwordA);
    final session = c.read(appSessionProvider);
    expect(session.isAuthenticated, isTrue);
    final response = await stGet('/users/me', session.token!);
    expect(response.statusCode, 200);
    expect(userData(response)['email'], StConfig.emailA);
    await openProfile(t);
    await waitFor(t, find.text(StConfig.emailA));
    await logoutFromProfile(t, c);
  });

  testWidgets('TC-ST-AUT-004 - Wrong password', (t) async {
    final c = await startStApp(t);
    await submitLogin(t, StConfig.emailA, '${StConfig.passwordA}Wrong');
    await waitFor(t, find.text('Thông tin đăng nhập không chính xác'));
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(c.read(appSessionProvider).isAuthenticated, isFalse);
  });

  testWidgets('TC-ST-AUT-008 - Logout revokes token and login again', (t) async {
    final c = await startStApp(t);
    await login(t, StConfig.emailA, StConfig.passwordA);
    final old = c.read(appSessionProvider).token!;
    await logout(t, c);
    expect((await stGet('/users/me', old)).statusCode, 401);
    await login(t, StConfig.emailA, StConfig.passwordA);
    final fresh = c.read(appSessionProvider).token!;
    expect(fresh == old, isFalse);
    final response = await stGet('/users/me', fresh);
    expect(response.statusCode, 200);
    expect(userData(response)['email'], StConfig.emailA);
    await logout(t, c);
  });

  testWidgets('TC-ST-AUT-001 - Register new temporary user', (t) async {
    final c = await startStApp(t);
    final email = 'st.aut001.${DateTime.now().microsecondsSinceEpoch}@example.com';
    await submitRegister(t, email, 'TestFinMate123!');
    await waitFor(t, find.byType(HomeScreen));
    final response = await stGet('/users/me', c.read(appSessionProvider).token!);
    expect(response.statusCode, 200);
    expect(userData(response)['email'], email);
    expect(userData(response)['full_name'], 'ST Temporary User');
    final token = c.read(appSessionProvider).token!;
    final accounts = await stGet('/accounts', token);
    expect(accounts.statusCode, 200);
    expect(accounts.data['data']['pagination']['total'], 1);
    expect(accounts.data['data']['accounts'][0]['account_type'], 'CASH');
    expect(accounts.data['data']['accounts'][0]['status'], 'ACTIVE');
    expect(num.parse(accounts.data['data']['accounts'][0]['initial_balance'].toString()), 0);
    for (final entry in {'INCOME': 9, 'EXPENSE': 48}.entries) {
      final categories = await stGet('/categories?type=${entry.key}', token);
      expect(categories.statusCode, 200);
      expect(categories.data['data']['pagination']['total'], entry.value);
    }
    // DB provisioning counts must also be verified separately before final PASS.
    // ignore: avoid_print
    print('ST fixture email: $email');
    await logout(t, c);
  });

  testWidgets('TC-ST-AUT-002 - Duplicate email rejected', (t) async {
    final c = await startStApp(t);
    await submitRegister(t, StConfig.emailA, 'TestFinMate123!');
    for (var i = 0; i < 650; i++) {
      await t.pump(const Duration(milliseconds: 100));
      if (c.read(authControllerProvider).fieldErrors['email']?.isNotEmpty == true) break;
    }
    final errors = c.read(authControllerProvider).fieldErrors['email'];
    expect(errors, isNotNull);
    expect(errors, isNotEmpty);
    await waitFor(t, find.text(errors!.first));
    expect(find.byType(RegistrationScreen), findsOneWidget);
    expect(c.read(appSessionProvider).isAuthenticated, isFalse);
    // DB: verify the original user and provisioning counts remain unchanged.
  });

  testWidgets('TC-ST-AUT-006 - Edit name, email read-only', (t) async {
    final c = await startStApp(t);
    await login(t, StConfig.emailA, StConfig.passwordA);
    await openProfile(t);
    await waitFor(t, find.text(StConfig.emailA));
    final token = c.read(appSessionProvider).token!;
    final before = await stGet('/users/me', token);
    expect(before.statusCode, 200);
    final original = userData(before)['full_name'] as String;
    final updated = 'ST User Updated ${DateTime.now().millisecondsSinceEpoch}';
    await tapVisible(t, find.text('Edit Profile'));
    await waitFor(t, find.byKey(const Key('profile-full-name')));
    final email = find.byType(TextField).at(1);
    expect(t.widget<TextField>(email).readOnly, isTrue);
    await fillField(t, 0, updated);
    FocusManager.instance.primaryFocus?.unfocus();
    await tapVisible(t, find.byKey(const Key('save-profile')));
    await waitFor(t, find.text(updated));
    final after = await stGet('/users/me', token);
    expect(after.statusCode, 200);
    expect(userData(after)['full_name'], updated);
    expect(userData(after)['email'], StConfig.emailA);
    // Restore fixture through the same UI.
    await tapVisible(t, find.text('Edit Profile'));
    await fillField(t, 0, original);
    FocusManager.instance.primaryFocus?.unfocus();
    await tapVisible(t, find.byKey(const Key('save-profile')));
    await waitFor(t, find.text(original));
    final restored = await stGet('/users/me', token);
    expect(restored.statusCode, 200);
    expect(userData(restored)['full_name'], original);
    await logoutFromProfile(t, c);
  });

  for (final valid in [true, false]) {
    testWidgets(valid ? 'TC-ST-AUT-007 - Change password' :
        'TC-ST-AUT-009 - Wrong current password', (t) async {
      if (!AppConfig.passwordChangeEnabled) {
        fail('ST precondition: ENABLE_PASSWORD_CHANGE=true required');
      }
      final c = await startStApp(t);
      final email = 'st.aut${valid ? "007" : "009"}.${DateTime.now().microsecondsSinceEpoch}@example.com';
      const oldPassword = 'TestFinMate123!';
      const newPassword = 'NewFinMate456!';
      await submitRegister(t, email, oldPassword);
      await waitFor(t, find.byType(HomeScreen));
      // ignore: avoid_print
      print('ST fixture email: $email');
      await openProfile(t);
      await tapVisible(t, find.text('Change Password'));
      await waitFor(t, find.byType(ChangePasswordScreen));
      await fillField(t, 0, valid ? oldPassword : 'WrongFinMate123!');
      await fillField(t, 1, newPassword);
      await fillField(t, 2, newPassword);
      FocusManager.instance.primaryFocus?.unfocus();
      await tapVisible(t, find.widgetWithText(FilledButton, 'Change Password'));
      if (valid) {
        await waitFor(t, find.text('Password changed. Other sessions were signed out.'));
      } else {
        await waitFor(t, find.text('The current password is incorrect.'));
        expect(find.byType(ChangePasswordScreen), findsOneWidget);
        await tapVisible(t, find.byIcon(Icons.arrow_back));
        await waitFor(t, find.text('Log Out'));
      }
      await logoutFromProfile(t, c);
      await submitLogin(t, email, valid ? oldPassword : newPassword);
      await waitFor(t, find.text('Thông tin đăng nhập không chính xác'));
      expect(c.read(appSessionProvider).isAuthenticated, isFalse);
      // Ensure the previous auth request has completed before retrying.
      expect(c.read(authControllerProvider).isLoading, isFalse);
      await fillField(t, 0, email);
      await fillField(t, 1, valid ? newPassword : oldPassword);
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pump();
      await tapVisible(t, find.widgetWithText(FilledButton, 'Log In'));
      for (var i = 0; i < 650; i++) {
        await t.pump(const Duration(milliseconds: 100));
        if (!c.read(authControllerProvider).isLoading) break;
      }
      final auth = c.read(authControllerProvider);
      expect(auth.isLoading, isFalse, reason: 'Login request did not finish');
      expect(c.read(appSessionProvider).isAuthenticated, isTrue,
          reason: 'Re-login rejected: ${auth.message ?? "no server message"}');
      await waitFor(t, find.byType(HomeScreen));
      final response = await stGet('/users/me', c.read(appSessionProvider).token!);
      expect(response.statusCode, 200);
      expect(userData(response)['email'], email);
      await logout(t, c);
    });
  }
}
