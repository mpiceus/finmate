import 'package:dio/dio.dart';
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

AuthRepository repository(Map<String, dynamic> body,
    {void Function(RequestOptions)? inspect}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
    inspect?.call(options);
    handler.resolve(Response(requestOptions: options, statusCode: 200, data: body));
  }));
  return AuthRepository(ApiClient(dio));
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
}
