import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../viewmodels/event_view_model.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<EventViewModel?>();
    if (model == null) return const SizedBox.shrink();
    final email = model.organizerEmail?.trim();
    return Scaffold(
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
                model.organizer,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (email != null && email.isNotEmpty) ...[
                const SizedBox(height: 8),
                SelectableText(email, textAlign: TextAlign.center),
              ],
              const SizedBox(height: 28),
              FilledButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Keluar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
