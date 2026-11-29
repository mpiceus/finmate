import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'token_storage.dart';

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => SecureTokenStorage(),
);
final appSessionProvider = Provider<AppSession>((ref) {
  final session = AppSession(ref.watch(tokenStorageProvider));
  ref.onDispose(session.dispose);
  return session;
});

class AppSession extends ChangeNotifier {
  AppSession(this._storage);
  final TokenStorage _storage;
  String? _token;
  bool get isAuthenticated => _token?.isNotEmpty ?? false;
  String? get token => _token;

  Future<void> restore() async {
    _token = await _storage.read();
    notifyListeners();
  }

  Future<void> establish(String token) async {
    await _storage.write(token);
    _token = token;
    notifyListeners();
  }

  Future<void> clear() async {
    await _storage.clear();
    _token = null;
    notifyListeners();
  }
}
