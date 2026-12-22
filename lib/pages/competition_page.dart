import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../models/competition.dart';
import '../models/participant.dart';
import '../viewmodels/event_view_model.dart';
import 'bracket_page.dart';
import 'competition_form.dart';
import 'participant_form.dart';

class CompetitionPage extends StatelessWidget {
  const CompetitionPage({
    super.key,
    required this.eventId,
    required this.competitionId,
  });
  final int eventId;
  final int competitionId;

  Future<void> openParticipantForm(
    BuildContext context,
    Competition competition, {
    Participant? participant,
  }) async {
    final name = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => ParticipantForm(
          team: competition.team,
          competitionId: competitionId,
          participant: participant,
        ),
      ),
    );
    if (!context.mounted || name == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$name ${participant == null ? 'ditambahkan' : 'diperbarui'}',
        ),
      ),
    );
  }

  Future<bool> confirmDelete(
    BuildContext context,
    String name,
    String details,
  ) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Hapus $name?'),
          content: Text(details),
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
      ) ??
      false;

  @override
  Widget build(BuildContext context) => Consumer<EventViewModel?>(
    builder: (context, model, _) {
      final competition = model?.competition(competitionId);
      if (model == null || competition == null) return const SizedBox.shrink();
      final participants = model.participants(competitionId);
      final locked = model.participantsLocked(competitionId);
      return Scaffold(
        appBar: AppBar(
          title: const Text('Detail lomba'),
          actions: [
            IconButton(
              tooltip: 'Edit lomba',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.of(context).push<String>(
                MaterialPageRoute(
                  builder: (_) => CompetitionForm(
                    eventId: eventId,
                    competition: competition,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Hapus lomba',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final confirmed = await confirmDelete(
                  context,
                  competition.name,
                  'Daftar peserta lomba ini ikut dihapus.',
                );
                if (!context.mounted || !confirmed) return;
                final error = await model.deleteCompetition(competitionId);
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
        floatingActionButton: locked
            ? null
            : FloatingActionButton.extended(
                onPressed: () => openParticipantForm(context, competition),
                icon: const Icon(Icons.person_add_outlined),
                label: Text(competition.team ? 'Tambah tim' : 'Tambah peserta'),
              ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
              children: [
                const Icon(Icons.emoji_events_outlined, size: 64, color: teal),
                const SizedBox(height: 24),
                Text(
                  competition.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  '${competition.team ? 'Tim' : 'Individu'} · Sistem gugur tunggal',
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.account_tree_outlined),
                    label: const Text('Bagan pertandingan'),
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) =>
                            BracketPage(competitionId: competitionId),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (locked)
                  const Text(
                    'Daftar peserta dikunci setelah pertandingan pertama dimulai.',
                  ),
                Text(
                  '${participants.length} ${competition.team ? 'tim' : 'peserta'}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                if (participants.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          const Icon(Icons.groups_outlined, size: 48),
                          const SizedBox(height: 12),
                          Text(
                            competition.team
                                ? 'Belum ada tim'
                                : 'Belum ada peserta',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                for (var index = 0; index < participants.length; index++)
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(child: Text('${index + 1}')),
                      title: Text(participants[index].name),
                      onTap: locked
                          ? null
                          : () => openParticipantForm(
                              context,
                              competition,
                              participant: participants[index],
                            ),
                      trailing: locked
                          ? null
                          : IconButton(
                              tooltip: 'Hapus ${participants[index].name}',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                final participant = participants[index];
                                final confirmed = await confirmDelete(
                                  context,
                                  participant.name,
                                  'Nama ini akan dihapus dari daftar lomba.',
                                );
                                if (!context.mounted || !confirmed) return;
                                final error = await model.deleteParticipant(
                                  competitionId,
                                  participant.id,
                                );
                                if (!context.mounted) return;
                                if (error != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(error)),
                                  );
                                  return;
                                }
                              },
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
