import 'package:finmate_app/core/auth/app_session.dart';
import 'package:finmate_app/features/home/presentation/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:dio/dio.dart';
import 'helpers/st_app.dart';
import 'helpers/st_config.dart';
import 'helpers/st_ui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('TC-ST-AUT-003 - Login A through real API', (tester) async {
    final container = await startStApp(tester);
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Log In'));
    await fillField(tester, 0, StConfig.emailA);
    await fillField(tester, 1, StConfig.passwordA);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Log In'));
    await waitFor(tester, find.byType(HomeScreen));
    final session = container.read(appSessionProvider);
    expect(session.isAuthenticated, isTrue);
    final dio = Dio(BaseOptions(
      baseUrl: 'http://10.0.2.2:8000/api/v1',
      headers: {'Authorization': 'Bearer ${session.token}', 'Accept': 'application/json'},
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 30),
    ));
    try {
      final response = await dio.get('/users/me');
      expect(response.statusCode, 200);
      final body = response.data;
      final data = body is Map ? (body['data'] ?? body) : null;
      final user = data is Map ? (data['user'] ?? data) : null;
      expect(user is Map ? user['email'] : null, StConfig.emailA);
    } finally {
      dio.close();
    }
    if (StConfig.demo) await tester.pump(const Duration(seconds: 5));
  });
}
