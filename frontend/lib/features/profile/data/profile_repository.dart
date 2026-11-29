import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import 'user_profile.dart';

abstract interface class ProfileRepository {
  Future<UserProfile> getProfile();
  Future<UserProfile> updateProfile(String fullName);
  Future<void> changePassword(Map<String, dynamic> payload);
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ApiProfileRepository(ref.watch(apiClientProvider)),
);

class ApiProfileRepository implements ProfileRepository {
  const ApiProfileRepository(this._client);
  final ApiClient _client;

  @override
  Future<UserProfile> getProfile() async =>
      _profile(await _client.get('/users/me'));

  @override
  Future<UserProfile> updateProfile(String fullName) async => _profile(
    await _client.patch('/users/me', data: {'full_name': fullName.trim()}),
  );

  @override
  Future<void> changePassword(Map<String, dynamic> payload) async {
    final response = await _client.patch('/users/me/password', data: payload);
    _profile(response);
  }
}

UserProfile _profile(Map<String, dynamic> response) {
  if (response['success'] != true || response['message'] is! String) {
    throw const FormatException('Invalid profile response envelope');
  }
  final data = response['data'];
  if (data is! Map || data['user'] is! Map) {
    throw const FormatException('Invalid profile response data');
  }
  return UserProfile.fromJson(Map<String, dynamic>.from(data['user'] as Map));
}
