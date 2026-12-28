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
    if (o.path == '/auth/logout') return ResponseBody.fromString('', 204);
    if (o.path == '/users/me' && o.headers['Authorization'] == null) {
      return response(401, {'message': 'Unauthenticated'});
    }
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
class ProfileHttp implements HttpClientAdapter {
  ProfileHttp(this.fail);
  final bool fail;
  String name = 'Account A';
  final requests = <RequestOptions>[];
  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? stream, Future<void>? cancel) async {
    requests.add(o);
    if (o.method == 'PATCH' && fail) {
      final field = o.path.endsWith('/password') ? 'current_password' : 'full_name';
      return ResponseBody.fromString(jsonEncode({'message':'Invalid input','errors':{field:['Invalid value']}}), 422,
        headers: {Headers.contentTypeHeader:[Headers.jsonContentType]});
    }
    if (o.method == 'PATCH' && o.path == '/users/me') name = (o.data as Map)['full_name'] as String;
    return ResponseBody.fromString(jsonEncode({'success':true,'message':'OK','data':{'user':{
      'user_id':1,'full_name':name,'email':'a@example.com'}}}),200,
      headers: {Headers.contentTypeHeader:[Headers.jsonContentType]});
  }
  @override
  void close({bool force = false}) {}
}
void main() {
  for (final id in ['098','099','100','101']) {
    test('TC-IT-AUT-$id profile mutation integration', () async {
      final fail = id == '099' || id == '101';
      final storage = MemoryStorage();
      final c = ProviderContainer(overrides:[tokenStorageProvider.overrideWithValue(storage)]);
      addTearDown(c.dispose);
      final http = ProfileHttp(fail);
      final dio = c.read(dioProvider)..httpClientAdapter = http;
      addTearDown(() => dio.close(force:true));
      await c.read(appSessionProvider).establish('A');
      if (id == '098' || id == '099') {
        expect((await c.read(currentUserProvider.future)).fullName, 'Account A');
        final result = await c.read(profileMutationProvider.notifier).update(' New Name ');
        final patch = http.requests.firstWhere((r) => r.method == 'PATCH');
        expect(patch.path, '/users/me');
        expect(patch.data, {'full_name':'New Name'});
        expect(patch.headers['Authorization'], 'Bearer A');
        if (fail) {
          expect(result, isNull);
          expect(c.read(profileMutationProvider).fieldErrors, {'full_name':['Invalid value']});
          expect((await c.read(currentUserProvider.future)).fullName, 'Account A');
        } else {
          expect(result?.fullName, 'New Name');
          expect(result?.email, 'a@example.com');
          final reloaded = await c.read(currentUserProvider.future);
          expect(reloaded.fullName, 'New Name');
          expect(reloaded.email, 'a@example.com');
          expect(http.requests.where((r) => r.method == 'GET' && r.path == '/users/me'), hasLength(2));
        }
        expect(c.read(profileMutationProvider).submitting, isFalse);
      } else {
        final result = await c.read(passwordMutationProvider.notifier).change(
          currentPassword:'OldPass1',password:'NewPass1',confirmation:'NewPass1');
        expect(result, !fail);
        expect(http.requests.single.path, '/users/me/password');
        expect(http.requests.single.data, {'current_password':'OldPass1','password':'NewPass1','password_confirmation':'NewPass1'});
        expect(http.requests.single.headers['Authorization'], 'Bearer A');
        expect(c.read(passwordMutationProvider).submitting, isFalse);
        if (fail) expect(c.read(passwordMutationProvider).fieldErrors, {'current_password':['Invalid value']});
      }
      expect(storage.token, 'A');
    });
  }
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
      addTearDown(() { if (id != '094') subscription.close(); });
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
        subscription.close();
        await auth.logout();
      } else {
        await expectLater(api.get('/expired'), throwsA(isA<UnauthorizedApiException>()));
      }
      expect(session.token, isNull);
      expect(storage.token, isNull);
      expect(await auth.login('b@example.com', 'Pass1234'), isTrue);
      expect((await c.read(currentUserProvider.future)).id, 2);
      expect(http.requests.last.headers['Authorization'], 'Bearer B');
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
      expect(adapter.requests.single.data, register
        ? {'full_name':'An','email':'a@example.com','password':'Pass1234','password_confirmation':'Pass1234'}
        : {'email':'a@example.com','password':'Pass1234'});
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
