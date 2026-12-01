import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.signedIn});
  final bool signedIn;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Profil')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const CircleAvatar(
              radius: 40,
              backgroundColor: Color(0xFFE1F2EF),
              child: Icon(Icons.person_outline, size: 44, color: teal),
            ),
            const SizedBox(height: 24),
            Text(
              signedIn ? 'Panitia' : 'Akun panitia',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              signedIn ? 'Acara saya' : 'Masuk untuk mengelola acara Anda.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: () => Navigator.pop(context, !signedIn),
              child: Text(signedIn ? 'Keluar' : 'Masuk'),
            ),
          ],
        ),
      ),
    ),
  );
}
