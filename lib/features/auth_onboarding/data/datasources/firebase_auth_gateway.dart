import 'package:firebase_auth/firebase_auth.dart';

/// Abstraction over FirebaseAuth SDK calls so remote data sources are unit-testable.
abstract interface class FirebaseAuthGateway {
  bool get hasSignedInUser;
  String? get currentUserEmail;

  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<void> createUserWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<void> sendEmailVerification();

  Future<void> signInWithCustomToken(String customToken);

  Future<void> signOut();
}

class FirebaseAuthGatewayImpl implements FirebaseAuthGateway {
  FirebaseAuthGatewayImpl({this._auth});

  final FirebaseAuth? _auth;

  FirebaseAuth get _firebaseAuth => _auth ?? FirebaseAuth.instance;

  @override
  bool get hasSignedInUser => _firebaseAuth.currentUser != null;

  @override
  String? get currentUserEmail => _firebaseAuth.currentUser?.email;

  @override
  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> sendEmailVerification() async {
    await _firebaseAuth.currentUser?.sendEmailVerification();
  }

  @override
  Future<void> signInWithCustomToken(String customToken) async {
    await _firebaseAuth.signInWithCustomToken(customToken);
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
