import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finmate_app/core/auth/app_session.dart';
import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/core/network/api_exception.dart';
import 'package:finmate_app/features/auth/presentation/auth_controller.dart';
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

void main() {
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
