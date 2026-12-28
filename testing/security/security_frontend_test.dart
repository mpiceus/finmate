import 'dart:async';
import 'dart:typed_data';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finmate_app/core/auth/token_storage.dart';
import 'package:finmate_app/core/auth/app_session.dart';
import 'package:finmate_app/core/network/api_client.dart';
import 'package:finmate_app/features/auth/presentation/auth_controller.dart';

class StubAdapter implements HttpClientAdapter {
  final started = Completer<void>();
  final release = Completer<void>();
  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? stream, Future<void>? cancel) async {
    final auth=o.headers['Authorization'];
    if(o.path.endsWith('/late')) {
      started.complete(); await release.future;
      return ResponseBody.fromString('{}',401,headers:{'content-type':['application/json']});
    }
    final status=o.path.endsWith('/logout')?204:o.path.endsWith('/expired')?401:200;
    final body=o.path.endsWith('/login')?{'data':{'token':'synthetic-A'}}:{'data':{'owner':auth=='Bearer synthetic-A'?'A':'C'}};
    return ResponseBody.fromString(status==204?'':jsonEncode(body),status,headers:{'content-type':['application/json']});
  }
  @override
  void close({bool force=false}) {}
}
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SecureTokenStorage storage;
  late ProviderContainer container;
  late AppSession session;
  late StubAdapter adapter;
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    storage=SecureTokenStorage();
    container=ProviderContainer(overrides:[tokenStorageProvider.overrideWithValue(storage)]);
    session=container.read(appSessionProvider);
    adapter=StubAdapter();
    container.read(dioProvider).httpClientAdapter=adapter;
  });
  tearDown(() => container.dispose());
  test('TC-SEC-043 secure adapter roundtrip and deletion', () async {
    await storage.write('synthetic-C');
    expect(await const FlutterSecureStorage().read(key:'finmate_access_token'),'synthetic-C');
    expect(await storage.read(),'synthetic-C');
    await storage.clear();
    expect(await const FlutterSecureStorage().read(key:'finmate_access_token'),isNull);
  });
  test('TC-SEC-044 logout clears session and restored storage', () async {
    await session.establish('synthetic-C');
    await container.read(authControllerProvider.notifier).logout();
    expect(session.isAuthenticated,isFalse);
    expect(await storage.read(),isNull);
    final restarted=AppSession(storage);
    await restarted.restore();
    expect(restarted.isAuthenticated,isFalse);
    restarted.dispose();
  });
  test('TC-SEC-045 current 401 clears C and A gets own response', () async {
    await session.establish('synthetic-C');
    final api=container.read(apiClientProvider);
    expect((await api.get('/profile'))['data']['owner'],'C');
    await expectLater(api.get('/expired'),throwsA(anything));
    expect(session.isAuthenticated,isFalse);
    expect(await storage.read(),isNull);
    expect(await container.read(authControllerProvider.notifier).login('a@example.com','synthetic'),isTrue);
    expect((await api.get('/profile'))['data']['owner'],'A');
  });
  test('TC-SEC-046 late C 401 must not clear A (source ID TC-SEC-045)', () async {
    await session.establish('synthetic-C');
    final api=container.read(apiClientProvider);
    final pending=expectLater(api.get('/late'),throwsA(anything));
    await adapter.started.future;
    await container.read(authControllerProvider.notifier).logout();
    expect(await container.read(authControllerProvider.notifier).login('a@example.com','synthetic'),isTrue);
    adapter.release.complete();
    await pending;
    expect(session.isAuthenticated,isTrue);
    expect(await storage.read(),'synthetic-A');
  });
}
