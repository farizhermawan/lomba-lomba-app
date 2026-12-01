import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key, required this.onSignIn});
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.waves_rounded, color: teal),
          SizedBox(width: 10),
          Text('Lomba-Lomba'),
        ],
      ),
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Image.asset(
              'assets/images/lomba-lomba-illustration.png',
              height: 220,
              fit: BoxFit.contain,
              semanticLabel: 'Ilustrasi lumba-lumba',
            ),
            const SizedBox(height: 24),
            Text(
              'Kelola lomba, dari bagan sampai juara.',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            const Text(
              'Masuk sebagai panitia demo untuk mencoba alur pengelolaan acara.',
            ),
            const SizedBox(height: 28),
            FilledButton(onPressed: onSignIn, child: const Text('Masuk')),
          ],
        ),
      ),
    ),
  );
}
