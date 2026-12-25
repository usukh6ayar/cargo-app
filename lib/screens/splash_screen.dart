import 'package:flutter/material.dart';

import '../theme.dart';

// session sergeej baih uyed tur haragdana
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const GradientBackground(
      child: Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}
