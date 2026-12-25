import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finmate_app/core/auth/app_session.dart';
import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/core/network/api_exception.dart';
import 'package:finmate_app/features/auth/presentation/auth_controller.dart';
import 'package:finmate_app/features/profile/presentation/providers/profile_controller.dart';
import 'aut_logic_test.dart' show MemoryStorage;

class StubHttp implements HttpClientAdapter {
  StubHttp(this.status, this.body);
  final int? status;
  final Map<String, dynamic> body;
  final requests = <RequestOptions>[];
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream,
      Future<void>? cancelFuture) async {
    requests.add(options);
    if (status == null) {
      throw DioException(requestOptions: options, type: DioExceptionType.connectionError);
    }
    return ResponseBody.fromString(jsonEncode(body), status!,
      headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});
  }
  @override
  void close({bool force = false}) {}
}

class SessionHttp implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final pending = Completer<ResponseBody>();
  final started = Completer<void>();
  bool delay = false;
  ResponseBody response(int code, Map<String,dynamic> body) =>
    ResponseBody.fromString(jsonEncode(body), code,
      headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});
  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? stream,
      Future<void>? cancel) async {
    requests.add(o);
    if (o.path == '/auth/login') {
      final email = (o.data as Map)['email'];
      return response(200, {'data': {'token': email == 'a@example.com' ? 'A' : 'B'}});
    }
    if (o.path == '/auth/logout') return response(200, {});
    if (o.path == '/users/me' && o.headers['Authorization'] != null) {
      final a = o.headers['Authorization'] == 'Bearer A';
      return response(200, {'success': true, 'message': 'OK', 'data': {'user': {
        'user_id': a ? 1 : 2, 'full_name': a ? 'Account A' : 'Account B',
        'email': a ? 'a@example.com' : 'b@example.com'}}});
    }
    if (o.path == '/expired') {
      if (delay) { started.complete(); return pending.future; }
      return response(401, {'message': 'Expired'});
    }
    return response(404, {'message': 'Unexpected request'});
  }
  @override
  void close({bool force = false}) {}
}
void main() {
  for (final id in ['092','093','094','095','096']) {
    test('TC-IT-AUT-$id session isolation', () async {
      final storage = MemoryStorage();
      final c = ProviderContainer(overrides: [tokenStorageProvider.overrideWithValue(storage)]);
      addTearDown(c.dispose);
      final http = SessionHttp();
      final dio = c.read(dioProvider)..httpClientAdapter = http;
      addTearDown(() => dio.close(force: true));
      final auth = c.read(authControllerProvider.notifier);
      final session = c.read(appSessionProvider);
      final api = c.read(apiClientProvider);
      expect(await auth.login('a@example.com', 'Pass1234'), isTrue);
      if (id == '092') {
        await api.get('/users/me');
        expect(http.requests.last.headers['Authorization'], 'Bearer A');
        return;
      }
      if (id == '093') {
        await expectLater(api.get('/expired'), throwsA(isA<UnauthorizedApiException>()));
        expect(session.token, isNull);
        expect(storage.token, isNull);
        return;
      }
      final subscription = c.listen(currentUserProvider, (_, __) {});
      addTearDown(subscription.close);
      expect((await c.read(currentUserProvider.future)).id, 1);
      if (id == '096') {
        http.delay = true;
        final request = api.get('/expired');
        final assertion = expectLater(request, throwsA(isA<UnauthorizedApiException>()));
        await http.started.future;
        await auth.logout();
        expect(await auth.login('b@example.com', 'Pass1234'), isTrue);
        http.pending.complete(http.response(401, {'message': 'Expired A'}));
        await assertion;
        expect(session.token, 'B');
        expect(storage.token, 'B');
        return;
      }
      if (id == '094') {
        await auth.logout();
      } else {
        await expectLater(api.get('/expired'), throwsA(isA<UnauthorizedApiException>()));
      }
      expect(session.token, isNull);
      expect(storage.token, isNull);
      expect(await auth.login('b@example.com', 'Pass1234'), isTrue);
      expect((await c.read(currentUserProvider.future)).id, 2);
      expect(session.token, 'B');
    });
  }
  for (final (id, register, status, body, expectedMessage) in [
    ('084', true, 201, <String,dynamic>{'data': {'token': 'token-A'}}, null),
    ('085', true, 422, <String,dynamic>{'message': 'Duplicate email', 'errors': {'email': ['Already registered']}}, 'Duplicate email'),
    ('086', false, 200, <String,dynamic>{'data': {'token': 'token-A'}}, null),
    ('087', false, 401, <String,dynamic>{'message': 'Invalid credentials'}, 'Invalid credentials'),
    ('088', false, 429, <String,dynamic>{'message': 'Too many requests'}, 'Too many requests'),
    ('089', false, null, <String,dynamic>{}, 'Không thể kết nối máy chủ.'),
  ]) {
    test('TC-IT-AUT-$id auth HTTP to session', () async {
      final storage = MemoryStorage();
      final container = ProviderContainer(overrides: [
        tokenStorageProvider.overrideWithValue(storage),
      ]);
      addTearDown(container.dispose);
      final adapter = StubHttp(status, body);
      final dio = container.read(dioProvider);
      dio.httpClientAdapter = adapter;
      addTearDown(() => dio.close(force: true));
      final controller = container.read(authControllerProvider.notifier);
      final result = register
        ? await controller.register(fullName: 'An', email: 'a@example.com',
          password: 'Pass1234', passwordConfirmation: 'Pass1234')
        : await controller.login('a@example.com', 'Pass1234');
      final session = container.read(appSessionProvider);
      final state = container.read(authControllerProvider);
      expect(adapter.requests, hasLength(1));
      expect(adapter.requests.single.path, register ? '/auth/register' : '/auth/login');
      expect(adapter.requests.single.method, 'POST');
      expect(state.isLoading, isFalse);
      expect(result, expectedMessage == null);
      expect(state.message, expectedMessage);
      expect(session.isAuthenticated, expectedMessage == null);
      expect(session.token, expectedMessage == null ? 'token-A' : null);
      expect(storage.token, expectedMessage == null ? 'token-A' : null);
      if (id == '085') {
        expect(state.fieldErrors, {'email': ['Already registered']});
      }
    });
  }
}
