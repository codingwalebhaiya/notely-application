import 'package:firebase_auth/firebase_auth.dart';

import "../../users/models/user_model.dart";
import "../../users/services/user_service.dart";
import "../../users/models/user_role.dart";

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserService _userService = UserService();

  // Register with email and password
  Future<UserCredential> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    // Create Firebase Authentication account.
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    // get firebase user
    final firebaseUser = credential.user;
    if (firebaseUser == null) {
      throw Exception('Failed to create user account');
    }

    // create user profile in Firestore
    final user = UserModel(
      uid: firebaseUser.uid,
      email: email.trim(),
      displayName: displayName.trim(),
      role: UserRole.user,
      createdAt: DateTime.now(),
    );

    // save user profile in Firestore
    await _userService.createUserProfile(user);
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

  // current logged-in user
  User? get currentUser => _auth.currentUser;

  // listen to login/logout/session changes
  Stream<User?> authStateChanges() => _auth.authStateChanges();
}
