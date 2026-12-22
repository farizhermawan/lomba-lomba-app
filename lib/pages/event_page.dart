import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

import 'package:provider/provider.dart';

import '../viewmodels/event_view_model.dart';
import 'competition_form.dart';
import 'competition_page.dart';
import 'event_form.dart';
import 'tv_code_dialog.dart';

class EventPage extends StatelessWidget {
  const EventPage({super.key, required this.eventId});

  final int eventId;

  Future<void> addCompetition(BuildContext context) async {
    final name = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => CompetitionForm(eventId: eventId)),
    );
    if (!context.mounted || name == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$name ditambahkan')));
  }

  @override
  Widget build(BuildContext context) => Consumer<EventViewModel?>(
    builder: (context, model, _) {
      final event = model?.event(eventId);
      if (model == null || event == null) return const SizedBox.shrink();
      final visible = model.visibleCompetitions(eventId);
      return Scaffold(
        appBar: AppBar(
          title: const Text('Detail acara'),
          actions: [
            IconButton(
              tooltip: 'Kode TV',
              icon: const Icon(Icons.tv_outlined),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => TvCodeDialog(
                  event: event,
                  api: model.api,
                  onExpired: model.onExpired,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Edit acara',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => EventForm(event: event)),
              ),
            ),
            IconButton(
              tooltip: 'Hapus acara',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text('Hapus ${event.name}?'),
                    content: const Text(
                      'Semua lomba dan peserta acara ini ikut dihapus.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Batal'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Hapus'),
                      ),
                    ],
                  ),
                );
                if (!context.mounted || confirmed != true) return;
                final error = await model.deleteEvent(eventId);
                if (!context.mounted) return;
                if (error != null) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(error)));
                  return;
                }
                Navigator.pop(context);
              },
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => addCompetition(context),
          icon: const Icon(Icons.add),
          label: const Text('Tambah lomba'),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
              children: [
                Text(
                  event.name,
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(event.details),
                const SizedBox(height: 24),
                Card(
                  color: teal,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.emoji_events_outlined,
                          color: Colors.white,
                          size: 40,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            '${model.competitionCount(eventId)} lomba',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Daftar lomba',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: ['Semua', 'Individu', 'Tim']
                      .map(
                        (label) => ChoiceChip(
                          label: Text(label),
                          selected: model.filter == label,
                          onSelected: (_) => model.selectFilter(label),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 16),
                if (visible.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Belum ada lomba dengan jenis peserta ini.'),
                  ),
                for (final competition in visible)
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFE1F2EF),
                        child: Icon(
                          competition.team
                              ? Icons.groups_outlined
                              : Icons.person_outline,
                          color: teal,
                        ),
                      ),
                      title: Text(
                        competition.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${competition.team ? 'Tim' : 'Individu'} · ${model.bracket(competition.id)?.champion != null
                            ? 'Selesai'
                            : model.participantsLocked(competition.id)
                            ? 'Berlangsung'
                            : 'Persiapan'}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => CompetitionPage(
                            eventId: eventId,
                            competitionId: competition.id,
                          ),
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
