import 'package:flutter/material.dart';
import '../features/auth/services/auth_service.dart';
import '../features/users/models/user_model.dart';

class HomeScreen extends StatelessWidget {
  final UserModel user;
  const HomeScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notely Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await AuthService().logout();
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // const Icon(Icons.account_circle, size: 80, color: Colors.indigo),
            // const SizedBox(height: 16),
            // const Text(
            //   'Welcome to Notely!',
            //   style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            // ),
            // const SizedBox(height: 12),
            // Text(user?.displayName ?? 'User'),
            // const SizedBox(height: 8),
            // Text(user?.email ?? ''),
            // const SizedBox(height: 20),
            // const Text('You are successfully logged in.'),

            Text('Welcome, ${user.displayName}'),
            Text('Email: ${user.email}'),
            Text('Role: ${user.role.name}'),
          ],
        ),
      ),
    );
  }
}
