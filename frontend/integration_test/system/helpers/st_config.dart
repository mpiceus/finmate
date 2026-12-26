import 'package:finmate_app/core/config/app_config.dart';

class StConfig {
  static const emailA = 'finmate.st.a@example.com';
  static const emailB = 'finmate.st.b@example.com';
  static const passwordA = String.fromEnvironment('ST_PASSWORD_A');
  static const demo = bool.fromEnvironment('ST_DEMO');
  static void validate() {
    if (AppConfig.apiBaseUrl != 'http://10.0.2.2:8000/api/v1') {
      throw StateError('ST requires the local emulator API; refusing other hosts.');
    }
    if (passwordA.isEmpty) throw StateError('Set ST_PASSWORD_A locally.');
  }
}
