import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Reference to users collection.
  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  // Create user profile.
  Future<void> createUserProfile(UserModel user) async {
    final data = user.toMap();
    data['createdAt'] =
        FieldValue.serverTimestamp(); // Use server timestamp for createdAt
    await _usersCollection.doc(user.uid).set(data);
  }

  // Get user profile.
  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await _usersCollection.doc(uid).get();

    if (!doc.exists) {
      return null;
    }

    final data = doc.data();
    if (data == null) {
      return null;
    }

    return UserModel.fromMap(data);
  }

  // Update user display name.
  Future<void> updateDisplayName(String uid, String displayName) async {
    await _usersCollection.doc(uid).update({'displayName': displayName.trim()});
  }
}
