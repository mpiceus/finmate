import 'package:finmate_app/core/auth/app_session.dart';
import 'package:finmate_app/features/auth/presentation/auth_screens.dart';
import 'package:finmate_app/features/home/presentation/screens/home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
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
    // DB provisioning counts must be verified separately before final PASS.
    // ignore: avoid_print
    print('ST fixture email: $email');
    await logout(t, c);
  });
}
