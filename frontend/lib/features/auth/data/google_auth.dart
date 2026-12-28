import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

const _serverClientId =
    '846214717612-qnunge5vlds2fbn02atji63scqaim0ee.apps.googleusercontent.com';

final googleAuthProvider = Provider<GoogleAuth>((ref) => GoogleSignInAuth());

abstract interface class GoogleAuth {
  Future<String?> getIdToken();
  Future<void> signOut();
}

class GoogleAuthException implements Exception {
  const GoogleAuthException(this.message);
  final String message;
}

class GoogleSignInAuth implements GoogleAuth {
  GoogleSignInAuth() : _signIn = GoogleSignIn.instance;
  final GoogleSignIn _signIn;
  Future<void>? _initialization;

  Future<void> _initialize() =>
      _initialization ??= _signIn.initialize(serverClientId: _serverClientId);

  @override
  Future<String?> getIdToken() async {
    try {
      await _initialize();
      if (!_signIn.supportsAuthenticate()) {
        throw const GoogleAuthException(
          'Đăng nhập Google không khả dụng trên thiết bị này.',
        );
      }
      final account = await _signIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const GoogleAuthException(
          'Không nhận được mã xác thực Google. Vui lòng thử lại.',
        );
      }
      return idToken;
    } on GoogleSignInException catch (error) {
      switch (error.code) {
        case GoogleSignInExceptionCode.canceled:
          return null;
        case GoogleSignInExceptionCode.clientConfigurationError:
          throw const GoogleAuthException(
            'Cấu hình Google chưa hợp lệ. Vui lòng kiểm tra OAuth và SHA-1.',
          );
        default:
          throw const GoogleAuthException(
            'Không thể đăng nhập Google. Vui lòng thử lại.',
          );
      }
    }
  }

  @override
  Future<void> signOut() async {
    if (_initialization == null) return;
    await _initialize();
    await _signIn.signOut();
  }
}
