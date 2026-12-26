import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import "../screens/login_screen.dart";
import "../../users/models/user_model.dart";
import "../../users/services/user_service.dart";
import "../../users/models/user_role.dart";
import "../../../home/home_screen.dart";
import "../../../admin/admin_dashboard.dart";

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),

      builder: (context, authSnapshot) {
        // 1. Authentication is loading.
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 2. Authentication error.
        if (authSnapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Authentication error.')),
          );
        }

        final firebaseUser = authSnapshot.data;

        // 3. User is not logged in.
        if (firebaseUser == null) {
          return const LoginScreen();
        }

        // 4. User is authenticated.
        // Load their Firestore profile.
        return UserProfileGate(
          key: ValueKey(firebaseUser.uid),
          firebaseUser: firebaseUser,
        );
      },
    );
  }
}

class UserProfileGate extends StatefulWidget {
  final User firebaseUser;

  const UserProfileGate({super.key, required this.firebaseUser});

  @override
  State<UserProfileGate> createState() => _UserProfileGateState();
}

class _UserProfileGateState extends State<UserProfileGate> {
  late Future<UserModel?> _profileFuture;

  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();

    _profileFuture = _loadProfile();
  }

  Future<UserModel?> _loadProfile() {
    return _userService.getUserProfile(widget.firebaseUser.uid);
  }

  void _retry() {
    setState(() {
      _profileFuture = _loadProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserModel?>(
      future: _profileFuture,

      builder: (context, snapshot) {
        // 1. Profile loading.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 2. Firestore/network error.
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Unable to load your profile.'),
                  const SizedBox(height: 12),
                  ElevatedButton(onPressed: _retry, child: const Text('Retry')),
                ],
              ),
            ),
          );
        }

        final profile = snapshot.data;

        // 3. Missing profile.
        if (profile == null) {
          return const Scaffold(
            body: Center(
              child: Text('User profile not found. Please contact support.'),
            ),
          );
        }

        // 4. Validate profile identity.
        if (profile.uid != widget.firebaseUser.uid ||
            profile.email != widget.firebaseUser.email) {
          return const Scaffold(
            body: Center(child: Text('Invalid user profile.')),
          );
        }

        // 5. Route according to role.
        switch (profile.role) {
          case UserRole.user:
            return HomeScreen(user: profile);

          case UserRole.admin:
            return AdminDashboard(user: profile);
        }
      },
    );
  }
}
