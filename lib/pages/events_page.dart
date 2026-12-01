import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../viewmodels/event_view_model.dart';
import 'event_form.dart';
import 'event_page.dart';
import 'profile_page.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key, required this.onLogout});
  final VoidCallback onLogout;

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  Future<void> openProfile() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const ProfilePage(signedIn: true)),
    );
    if (!mounted || result == null) return;
    if (!result) widget.onLogout();
  }

  @override
  Widget build(BuildContext context) => Consumer<EventViewModel?>(
    builder: (context, model, _) {
      if (model == null) return const SizedBox.shrink();
      return Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.of(context)
              .push<void>(MaterialPageRoute(builder: (_) => const EventForm())),
          icon: const Icon(Icons.add),
          label: const Text('Tambah acara'),
        ),
        appBar: AppBar(
          actions: [
            IconButton(
              tooltip: 'Profil',
              onPressed: openProfile,
              icon: Icon(Icons.account_circle, color: teal),
            ),
          ],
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
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
              children: [
                Text(
                  'Halo, Panitia',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 24),
                Text(
                  'Acara saya',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                for (final event in model.events)
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        model.selectFilter('Semua');
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => EventPage(eventId: event.id),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Chip(
                              label: Text('Persiapan'),
                              avatar: Icon(Icons.flag_outlined, size: 18),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              event.name,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 8),
                            Text(event.details),
                            const SizedBox(height: 24),
                            const Row(
                              children: [
                                Icon(Icons.emoji_events_outlined, color: teal),
                                SizedBox(width: 8),
                                Text('Kelola lomba'),
                                Spacer(),
                                Icon(Icons.arrow_forward),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
