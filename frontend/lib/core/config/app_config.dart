class AppConfig {
  const AppConfig._();
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://finmate-backend-sv9v.onrender.com/api/v1',
  );
  // Enable only after PATCH /users/me/password has been deployed and verified.
  static const passwordChangeEnabled = bool.fromEnvironment(
    'ENABLE_PASSWORD_CHANGE',
    defaultValue: false,
  );
  static const connectTimeout = Duration(seconds: 20);
  static const receiveTimeout = Duration(seconds: 30);
  static const sendTimeout = Duration(seconds: 20);
}
