import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bracket.dart';
import '../viewmodels/event_view_model.dart';

class BracketPage extends StatelessWidget {
  const BracketPage({super.key, required this.competitionId});

  final int competitionId;

  Future<void> showError(
    BuildContext context,
    Future<String?> operation,
  ) async {
    final error = await operation;
    if (!context.mounted) return;
    if (error == null) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context) => Consumer<EventViewModel?>(
    builder: (context, model, _) {
      final competition = model?.competition(competitionId);
      if (model == null || competition == null) return const SizedBox.shrink();
      final bracket = model.bracket(competitionId);
      return Scaffold(
        appBar: AppBar(title: const Text('Bagan pertandingan')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  competition.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                if (bracket == null)
                  const Text(
                    'Tambahkan minimal dua peserta atau tim untuk membuat bagan.',
                  ),
                if (bracket?.locked != true)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      onPressed: model.participants(competitionId).length < 2
                          ? null
                          : () => showError(
                              context,
                              model.generateBracket(competitionId),
                            ),
                      icon: const Icon(Icons.shuffle),
                      label: Text(
                        bracket == null ? 'Buat bagan' : 'Acak ulang',
                      ),
                    ),
                  ),
                if (bracket != null)
                  ..._bracketSections(
                    context,
                    model,
                    competitionId,
                    bracket,
                    actions: (match) => switch (match.status) {
                      MatchStatus.ready => [
                        FilledButton(
                          onPressed: () => showError(
                            context,
                            model.startMatch(competitionId, match),
                          ),
                          child: const Text('Mulai pertandingan'),
                        ),
                      ],
                      MatchStatus.active => [
                        TextButton(
                          onPressed: () => showError(
                            context,
                            model.cancelMatch(competitionId, match),
                          ),
                          child: const Text('Batalkan mulai'),
                        ),
                        FilledButton(
                          onPressed: () => showResult(context, model, match),
                          child: const Text('Catat hasil'),
                        ),
                      ],
                      MatchStatus.completed when bracket.canCorrect(match) => [
                        OutlinedButton(
                          onPressed: () => showResult(context, model, match),
                          child: const Text('Koreksi hasil'),
                        ),
                      ],
                      _ => const [],
                    },
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Future<void> showResult(
    BuildContext context,
    EventViewModel model,
    BracketMatch match,
  ) => showDialog<void>(
    context: context,
    builder: (_) => _ResultDialog(
      match: match,
      name: (id) => model.participantName(competitionId, id),
      save: (winner, first, second) =>
          model.recordMatch(competitionId, match, winner, first, second),
    ),
  );
}

List<Widget> _bracketSections(
  BuildContext context,
  EventViewModel model,
  int competitionId,
  Bracket bracket, {
  required List<Widget> Function(BracketMatch) actions,
}) {
  final rounds = bracket.rounds;
  String name(int? id) => model.participantName(competitionId, id);
  return [
    if (bracket.champion case final champion?)
      Card(
        child: ListTile(
          leading: const Icon(Icons.emoji_events),
          title: Text('Juara · ${name(champion)}'),
        ),
      ),
    for (var index = 0; index < rounds.length; index++) ...[
      const SizedBox(height: 16),
      Text(
        index == rounds.length - 1 ? 'Final' : 'Babak ${index + 1}',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      for (final match in rounds[index])
        _MatchCard(match: match, name: name, actions: actions(match)),
    ],
  ];
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({
    required this.match,
    required this.name,
    required this.actions,
  });

  final BracketMatch match;
  final String Function(int?) name;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final status = switch (match.status) {
      MatchStatus.waiting => 'Menunggu Peserta',
      MatchStatus.ready => 'Siap Bertanding',
      MatchStatus.active => 'Sedang Bertanding',
      MatchStatus.completed => 'Selesai',
      MatchStatus.bye => 'Lolos otomatis (bye)',
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pertandingan ${match.index + 1} · $status',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text('${name(match.first)}    ${match.firstScore ?? '—'}'),
            if (match.status != MatchStatus.bye)
              Text('${name(match.second)}    ${match.secondScore ?? '—'}'),
            if (match.winner != null) Text('Pemenang · ${name(match.winner)}'),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: actions),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultDialog extends StatefulWidget {
  const _ResultDialog({
    required this.match,
    required this.name,
    required this.save,
  });

  final BracketMatch match;
  final String Function(int?) name;
  final Future<String?> Function(int, int?, int?) save;

  @override
  State<_ResultDialog> createState() => _ResultDialogState();
}

class _ResultDialogState extends State<_ResultDialog> {
  late int? winner = widget.match.winner;
  late String first = widget.match.firstScore?.toString() ?? '';
  late String second = widget.match.secondScore?.toString() ?? '';
  String? error;

  Future<void> submit() async {
    final firstScore = int.tryParse(first.trim());
    final secondScore = int.tryParse(second.trim());
    if ((first.trim().isNotEmpty && firstScore == null) ||
        (second.trim().isNotEmpty && secondScore == null)) {
      setState(() => error = 'Skor harus berupa bilangan bulat.');
      return;
    }
    final selected = winner;
    if (selected == null) {
      setState(() => error = 'Pilih pemenang.');
      return;
    }
    final failure = await widget.save(selected, firstScore, secondScore);
    if (!mounted) return;
    if (failure == null) {
      Navigator.pop(context);
    } else {
      setState(() => error = failure);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.match.winner == null ? 'Catat hasil' : 'Koreksi hasil'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DropdownButtonFormField<int>(
          initialValue: winner,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Pemenang'),
          items: [
            for (final id in [widget.match.first!, widget.match.second!])
              DropdownMenuItem(
                value: id,
                child: Text(widget.name(id), overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (id) => setState(() => winner = id),
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: first,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Skor ${widget.name(widget.match.first)} (opsional)',
          ),
          onChanged: (value) => first = value,
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: second,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Skor ${widget.name(widget.match.second)} (opsional)',
          ),
          onChanged: (value) => second = value,
        ),
        if (error case final message?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              message,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Batal'),
      ),
      FilledButton(onPressed: submit, child: const Text('Simpan hasil')),
    ],
  );
}
