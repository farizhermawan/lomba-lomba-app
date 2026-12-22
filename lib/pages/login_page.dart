import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({
    super.key,
    required this.onSignIn,
    required this.online,
    required this.loading,
    this.message,
    this.onTicket,
  });
  final VoidCallback onSignIn;
  final bool online;
  final bool loading;
  final String? message;
  final ValueChanged<String>? onTicket;

  Future<void> enterTicket(BuildContext context) async {
    var ticket = '';
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kode akses pengembangan'),
        content: TextField(
          autofocus: true,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          onChanged: (value) => ticket = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, ticket),
            child: const Text('Masuk'),
          ),
        ],
      ),
    );
    if (value != null && value.isNotEmpty && context.mounted) {
      onTicket?.call(value);
    }
  }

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
            const SizedBox(height: 28),
            if (message != null)
              Text(
                message!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (loading)
              const Center(child: CircularProgressIndicator())
            else ...[
              FilledButton(
                onPressed: onSignIn,
                child: Text(online ? 'Masuk dengan Google' : 'Masuk'),
              ),
              if (onTicket != null)
                TextButton(
                  onPressed: () => enterTicket(context),
                  child: const Text('Gunakan kode akses'),
                ),
            ],
          ],
        ),
      ),
    ),
  );
}
