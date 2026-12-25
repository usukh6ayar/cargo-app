import 'package:flutter/material.dart';

import '../theme.dart';
import 'user_home_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Админ'),
          actions: const [LogoutButton()],
        ),
        body: const Center(child: Text('Бүх ачаа')),
      ),
    );
  }
}
