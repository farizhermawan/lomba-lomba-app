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
  void addEvent() {
    Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => const EventForm()));
  }

  Future<void> openProfile() async {
    final result = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const ProfilePage()));
    if (!mounted || result == null) return;
    if (!result) widget.onLogout();
  }

  @override
  Widget build(BuildContext context) => Consumer<EventViewModel?>(
    builder: (context, model, _) {
      if (model == null) return const SizedBox.shrink();
      final events = model.events;
      final list = events.isEmpty
          ? _FirstEvent(onCreate: addEvent)
          : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  'Halo, ${model.organizer}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 24),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Text(
                      'Acara saya',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    FilledButton.icon(
                      onPressed: addEvent,
                      icon: const Icon(Icons.add),
                      label: const Text('Tambah acara'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final event in events)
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
                            Chip(
                              label: Text(
                                model
                                        .competitions(event.id)
                                        .any(
                                          (c) => model.participantsLocked(c.id),
                                        )
                                    ? 'Pertandingan'
                                    : 'Persiapan',
                              ),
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
            );
      return Scaffold(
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
              Flexible(
                child: Text('Lomba-Lomba', overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: model.api == null
                ? list
                : RefreshIndicator(
                    onRefresh: () async {
                      final error = await model.refresh();
                      if (error != null && context.mounted) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(error)));
                      }
                    },
                    child: list,
                  ),
          ),
        ),
      );
    },
  );
}

class _FirstEvent extends StatelessWidget {
  const _FirstEvent({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/lomba-lomba-illustration.png',
                    height: (constraints.maxHeight * .28).clamp(104.0, 212.0),
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Buat acara pertamamu',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 340),
                    child: Text(
                      'Dalam satu acara, kamu bisa menambahkan beberapa lomba, seperti balap karung dan tarik tambang.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: onCreate,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(196, 52),
                      textStyle: theme.textTheme.titleMedium,
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Buat acara'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
