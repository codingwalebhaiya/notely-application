import 'package:flutter/material.dart';

import '../features/users/models/user_model.dart';
import '../features/auth/services/auth_service.dart';

class AdminDashboard extends StatelessWidget {
  final UserModel user;

  const AdminDashboard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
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
            const Icon(Icons.admin_panel_settings, size: 60),
            const Text('Welcome Administrator'),
            Text(user.displayName),
            Text('Role: ${user.role.name}'),
          ],
        ),
      ),
    );
  }
}
