import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Abstraction over Firebase ID tokens and App Check tokens for testability.
abstract interface class TokenProvider {
  Future<String?> getIdToken({bool forceRefresh = false});
  Future<String?> getAppCheckToken();
  Future<void> signOut();
}

class FirebaseTokenProvider implements TokenProvider {
  FirebaseTokenProvider({
    this._auth,
    this._appCheck,
  });

  final FirebaseAuth? _auth;
  final FirebaseAppCheck? _appCheck;

  FirebaseAuth get _firebaseAuth => _auth ?? FirebaseAuth.instance;
  FirebaseAppCheck get _firebaseAppCheck =>
      _appCheck ?? FirebaseAppCheck.instance;

  @override
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    return _firebaseAuth.currentUser?.getIdToken(forceRefresh);
  }

  @override
  Future<String?> getAppCheckToken() async {
    try {
      return await _firebaseAppCheck.getToken();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}

/// In-memory token provider used when `authMode == 'local'` (bypasses Firebase).
class LocalTokenProvider implements TokenProvider {
  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  @override
  Future<String?> getIdToken({bool forceRefresh = false}) async => _token;

  @override
  Future<String?> getAppCheckToken() async => null;

  @override
  Future<void> signOut() async {
    _token = null;
  }
}
