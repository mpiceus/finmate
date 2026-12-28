import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finmate_app/core/network/api_exception.dart';
import 'package:finmate_app/features/auth/presentation/auth_controller.dart';
import 'package:finmate_app/core/auth/app_session.dart';
import 'package:finmate_app/core/auth/token_storage.dart';
import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/features/auth/data/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryStorage implements TokenStorage {
  String? token;
  bool failWrite = false, failClear = false;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String value) async {
    if (failWrite) throw StateError('write failed');
    token = value;
  }
  @override
  Future<void> clear() async {
    if (failClear) throw StateError('clear failed');
    token = null;
  }
}

class StubApiClient implements ApiClient {
  StubApiClient(this.body, this.inspect);
  final Map<String, dynamic> body;
  final void Function(RequestOptions)? inspect;
  @override
  Future<Map<String, dynamic>> post(String path, {Object? data}) async {
    inspect?.call(RequestOptions(path: path, method: 'POST', data: data));
    return body;
  }
  @override
  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) =>
      throw UnsupportedError('get');
  @override
  Future<Map<String, dynamic>> patch(String path, {Object? data}) =>
      throw UnsupportedError('patch');
  @override
  Future<Map<String, dynamic>> postMultipart(String path, {required FormData data, required CancelToken cancelToken, required Duration timeout}) => throw UnsupportedError('postMultipart');
  @override
  Future<void> delete(String path, {Object? data}) =>
      throw UnsupportedError('delete');
}
AuthRepository repository(Map<String, dynamic> body,
    {void Function(RequestOptions)? inspect}) =>
    AuthRepository(StubApiClient(body, inspect));

class StubAuthRepository implements AuthRepository {
  StubAuthRepository(this.error);
  final Object error;
  @override
  Future<String> login({required String email, required String password}) async =>
      throw error;
  @override
  Future<String> register({required String fullName, required String email,
    required String password, required String passwordConfirmation}) async =>
      throw error;
  @override
  Future<String> loginWithGoogle(String idToken) async => throw error;
  @override
  Future<void> logout() => throw UnsupportedError('logout');
}

void main() {
  const success = {'data': {'token': 'token-A'}};
  test('TC-UT-AUT-013 login normalization', () async {
    final repo = repository(success, inspect: (r) {
      expect(r.method, 'POST');
      expect(r.path, '/auth/login');
      expect(r.data, {'email': 'user@example.com', 'password': ' Pass123 '});
    });
    expect(await repo.login(email: ' USER@Example.com ', password: ' Pass123 '), 'token-A');
  });
  test('TC-UT-AUT-014 register normalization', () async {
    final repo = repository(success, inspect: (r) {
      expect(r.method, 'POST');
      expect(r.path, '/auth/register');
      expect(r.data, {'full_name': 'An', 'email': 'user@example.com',
        'password': 'Pass1234', 'password_confirmation': 'Pass1234'});
    });
    expect(await repo.register(fullName: ' An ', email: ' USER@Example.com ',
      password: 'Pass1234', passwordConfirmation: 'Pass1234'), 'token-A');
  });
  test('TC-UT-AUT-015 missing token', () async {
    await expectLater(repository({'data': {}}).login(email: 'a@example.com',
      password: 'Pass1234'), throwsFormatException);
  });
  test('TC-UT-AUT-016 empty token must not authenticate', () async {
    await expectLater(repository({'data': {'token': ''}}).login(
      email: 'a@example.com', password: 'Pass1234'), throwsFormatException);
  });
  test('TC-UT-AUT-017 restore token', () async {
    final storage = MemoryStorage()..token = 'token-A';
    final session = AppSession(storage);
    addTearDown(session.dispose);
    await session.restore();
    expect(session.token, 'token-A');
    expect(session.isAuthenticated, isTrue);
  });
  test('TC-UT-AUT-018 restore absent token', () async {
    final session = AppSession(MemoryStorage());
    addTearDown(session.dispose);
    await session.restore();
    expect(session.token, isNull);
    expect(session.isAuthenticated, isFalse);
  });
  test('TC-UT-AUT-019 storage write failure', () async {
    final storage = MemoryStorage()..failWrite = true;
    final session = AppSession(storage);
    addTearDown(session.dispose);
    await expectLater(session.establish('token-A'), throwsStateError);
    expect(session.isAuthenticated, isFalse);
    expect(storage.token, isNull);
  });
  test('TC-UT-AUT-020 characterization storage clear failure', () async {
    final storage = MemoryStorage();
    final session = AppSession(storage);
    addTearDown(session.dispose);
    await session.establish('token-A');
    storage.failClear = true;
    await expectLater(session.clear(), throwsStateError);
    print('OBSERVED TC-UT-AUT-020 ramAuthenticated=${session.isAuthenticated} storagePresent=${storage.token != null}');
  });

  test('TC-UT-AUT-021 controller maps validation errors', () async {
    final storage = MemoryStorage();
    final container = ProviderContainer(overrides: [
      tokenStorageProvider.overrideWithValue(storage),
      authRepositoryProvider.overrideWithValue(StubAuthRepository(
        const ValidationApiException('Email already exists', {'email': ['Duplicate email']}))),
    ]);
    addTearDown(container.dispose);
    final result = await container.read(authControllerProvider.notifier).register(
      fullName: 'An', email: 'a@example.com', password: 'Abc12345',
      passwordConfirmation: 'Abc12345');
    final state = container.read(authControllerProvider);
    expect(result, isFalse);
    expect(state.fieldErrors, {'email': ['Duplicate email']});
    expect(state.message, 'Email already exists');
    expect(state.isLoading, isFalse);
    expect(storage.token, isNull);
  });
  test('TC-UT-AUT-022 controller maps unexpected error', () async {
    final storage = MemoryStorage();
    final container = ProviderContainer(overrides: [
      tokenStorageProvider.overrideWithValue(storage),
      authRepositoryProvider.overrideWithValue(StubAuthRepository(StateError('unexpected'))),
    ]);
    addTearDown(container.dispose);
    final result = await container.read(authControllerProvider.notifier)
        .login('a@example.com', 'Abc12345');
    final state = container.read(authControllerProvider);
    expect(result, isFalse);
    expect(state.message, 'Không thể hoàn tất đăng nhập. Vui lòng thử lại.');
    expect(state.isLoading, isFalse);
    expect(storage.token, isNull);
  });
}
