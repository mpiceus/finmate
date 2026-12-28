import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);

class AuthRepository {
  const AuthRepository(this._client);
  final ApiClient _client;

  Future<String> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      '/auth/login',
      data: {'email': email.trim().toLowerCase(), 'password': password},
    );
    return _token(response);
  }

  Future<String> register({
    required String fullName,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _client.post(
      '/auth/register',
      data: {
        'full_name': fullName.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
    return _token(response);
  }

  Future<void> logout() async {
    await _client.post('/auth/logout');
  }

  Future<String> loginWithGoogle(String idToken) async {
    final response = await _client.post(
      '/auth/google',
      data: {'id_token': idToken},
    );
    return _token(response);
  }

  String _token(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is Map && data['token'] is String) return data['token'] as String;
    throw const FormatException(
      'Authentication response did not contain a token.',
    );
  }
}
