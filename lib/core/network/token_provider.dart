import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

/// Persistent token provider used when `authMode == 'local'` (bypasses Firebase
/// and survives hot restarts via SharedPreferences).
class LocalTokenProvider implements TokenProvider {
  static const _storageKey = 'local_auth_token';
  String? _token;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_storageKey);
  }

  void setToken(String? token) {
    _token = token;
    SharedPreferences.getInstance().then((prefs) {
      if (token == null || token.isEmpty) {
        prefs.remove(_storageKey);
      } else {
        prefs.setString(_storageKey, token);
      }
    });
  }

  @override
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    if (_token == null) {
      await load();
    }
    return _token;
  }

  @override
  Future<String?> getAppCheckToken() async => null;

  @override
  Future<void> signOut() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
