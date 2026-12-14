import 'package:flutter/material.dart';
import '../models/user.dart';

class HomeScreen extends StatelessWidget {
  final UserRole role;

  const HomeScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ManageMySite')),
      body: Center(
        child: Text('Selected Role: ${role.name}'),
      ),
    );
  }
}
