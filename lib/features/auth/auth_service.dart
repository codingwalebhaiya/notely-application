import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // current logged-in user
  User? get currentUser => _auth.currentUser;

  // listen to login/logout/session changes
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  // Register with email and password
  Future<UserCredential> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await credential.user?.updateDisplayName(fullName.trim());
    return credential;
  }

  // login
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return credential;
  }

  // logout
  Future<void> logout() async {
    await _auth.signOut();
  }
}
