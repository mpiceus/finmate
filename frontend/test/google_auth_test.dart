import 'dart:async';

import 'package:dio/dio.dart';
import 'package:finmate_app/core/auth/app_session.dart';
import 'package:finmate_app/core/auth/token_storage.dart';
import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/core/network/api_exception.dart';
import 'package:finmate_app/features/auth/data/auth_repository.dart';
import 'package:finmate_app/features/auth/data/google_auth.dart';
import 'package:finmate_app/features/auth/presentation/auth_controller.dart';
import 'package:finmate_app/features/auth/presentation/auth_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late _Google google;
  late _Repository repository;
  late _Storage storage;
  late AppSession session;
  late ProviderContainer container;

  setUp(() {
    google = _Google();
    repository = _Repository();
    storage = _Storage();
    session = AppSession(storage);
    container = ProviderContainer(
      overrides: [
        googleAuthProvider.overrideWithValue(google),
        authRepositoryProvider.overrideWithValue(repository),
        appSessionProvider.overrideWithValue(session),
      ],
    );
  });
  tearDown(() {
    container.dispose();
    session.dispose();
  });

  test('Google ID token is exchanged and FinMate session persists', () async {
    google.result = 'google-id-token';
    final controller = container.read(authControllerProvider.notifier);
    expect(await controller.loginWithGoogle(), isTrue);
    expect(repository.received, 'google-id-token');
    expect(session.token, 'finmate-token');
    expect(await storage.read(), 'finmate-token');
    expect(container.read(authControllerProvider).message, isNull);
  });

  test('cancel leaves session unchanged and shows no error', () async {
    expect(
      await container.read(authControllerProvider.notifier).loginWithGoogle(),
      isFalse,
    );
    expect(repository.calls, 0);
    expect(session.isAuthenticated, isFalse);
    expect(container.read(authControllerProvider).message, isNull);
  });

  test('missing ID token is reported without backend call', () async {
    google.error = const GoogleAuthException(
      'Không nhận được mã xác thực Google. Vui lòng thử lại.',
    );
    expect(
      await container.read(authControllerProvider.notifier).loginWithGoogle(),
      isFalse,
    );
    expect(repository.calls, 0);
    expect(
      container.read(authControllerProvider).message,
      contains('Không nhận được mã'),
    );
  });

  test('backend conflict does not establish a session', () async {
    google.result = 'google-id-token';
    repository.error = const ConflictApiException('conflict');
    expect(
      await container.read(authControllerProvider.notifier).loginWithGoogle(),
      isFalse,
    );
    expect(session.isAuthenticated, isFalse);
    expect(
      container.read(authControllerProvider).message,
      contains('phương thức khác'),
    );
  });

  test(
    'second tap is ignored while Google authentication is pending',
    () async {
      final pending = Completer<String?>();
      google.pending = pending.future;
      final controller = container.read(authControllerProvider.notifier);
      final first = controller.loginWithGoogle();
      expect(container.read(authControllerProvider).isLoading, isTrue);
      expect(await controller.loginWithGoogle(), isFalse);
      expect(google.calls, 1);
      pending.complete('google-id-token');
      expect(await first, isTrue);
      expect(repository.calls, 1);
    },
  );
  testWidgets('Sign Up renders Google option without overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: RegistrationScreen()),
      ),
    );
    expect(find.byType(RegistrationScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _Google implements GoogleAuth {
  String? result;
  Object? error;
  Future<String?>? pending;
  int calls = 0;
  @override
  Future<String?> getIdToken() async {
    calls++;
    if (error != null) throw error!;
    return pending ?? result;
  }

  @override
  Future<void> signOut() async {}
}

class _Repository extends AuthRepository {
  _Repository() : super(ApiClient(Dio()));
  String? received;
  Object? error;
  int calls = 0;
  @override
  Future<String> loginWithGoogle(String idToken) async {
    calls++;
    received = idToken;
    if (error != null) throw error!;
    return 'finmate-token';
  }
}

class _Storage implements TokenStorage {
  String? token;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String value) async => token = value;
  @override
  Future<void> clear() async => token = null;
}
