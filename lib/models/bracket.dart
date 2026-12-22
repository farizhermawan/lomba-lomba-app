import 'dart:math';

enum MatchStatus { waiting, ready, active, completed, bye }

class BracketMatch {
  const BracketMatch({
    required this.round,
    required this.index,
    required this.first,
    required this.second,
    required this.status,
    this.winner,
    this.firstScore,
    this.secondScore,
  });

  final int round;
  final int index;
  final int? first;
  final int? second;
  final MatchStatus status;
  final int? winner;
  final int? firstScore;
  final int? secondScore;
}

class Bracket {
  Bracket(List<int> participants, {Random? random})
    : this.seeded(List.of(participants)..shuffle(random));

  // Pertahankan urutan saat membuka bagan yang sudah diundi.
  Bracket.seeded(List<int> participants) {
    if (participants.length < 2) {
      throw ArgumentError('A bracket needs at least two participants.');
    }
    var size = 2;
    while (size < participants.length) {
      size *= 2;
    }
    final byes = size - participants.length;
    var cursor = 0;
    _seeds = List.generate(size ~/ 2, (index) {
      final first = participants[cursor++];
      return (first, index < byes ? null : participants[cursor++]);
    });
    _roundSizes = [
      for (var matches = size ~/ 2; matches > 0; matches ~/= 2) matches,
    ];
  }

  factory Bracket.fromServer(Map<String, dynamic> data) {
    final rounds = data['rounds'] as List;
    final ids = [
      for (final match in rounds.first as List)
        ...[match['first'], match['second']].whereType<int>(),
    ];
    final bracket = Bracket.seeded(ids);
    for (final (r, round) in rounds.indexed) {
      for (final (i, match) in (round as List).indexed) {
        final key = (r, i);
        if (match['started'] == true) bracket._started.add(key);
        if (match['status'] == 'active') bracket._active.add(key);
        if (match['status'] == 'completed') {
          bracket._results[key] = (
            match['winner'] as int,
            match['first_score'] as int?,
            match['second_score'] as int?,
          );
        }
      }
    }
    return bracket;
  }

  late final List<(int, int?)> _seeds;
  late final List<int> _roundSizes;
  final _active = <(int, int)>{};
  final _results = <(int, int), (int, int?, int?)>{};
  final _started = <(int, int)>{};

  bool get locked => _started.isNotEmpty;
  int? get champion => rounds.last.single.winner;

  List<List<BracketMatch>> get rounds {
    final rounds = <List<BracketMatch>>[];
    for (var round = 0; round < _roundSizes.length; round++) {
      rounds.add(
        List.generate(_roundSizes[round], (index) {
          final (first, second) = round == 0
              ? _seeds[index]
              : (
                  rounds.last[index * 2].winner,
                  rounds.last[index * 2 + 1].winner,
                );
          final result = _results[(round, index)];
          final bye = round == 0 && second == null;
          final status = switch ((
            bye,
            result != null,
            _active.contains((round, index)),
            first != null && second != null,
          )) {
            (true, _, _, _) => MatchStatus.bye,
            (_, true, _, _) => MatchStatus.completed,
            (_, _, true, _) => MatchStatus.active,
            (_, _, _, true) => MatchStatus.ready,
            _ => MatchStatus.waiting,
          };
          return BracketMatch(
            round: round,
            index: index,
            first: first,
            second: second,
            status: status,
            winner: bye ? first : result?.$1,
            firstScore: result?.$2,
            secondScore: result?.$3,
          );
        }),
      );
    }
    return rounds;
  }

  bool canCorrect(BracketMatch match) {
    if (match.status != MatchStatus.completed) return false;
    final next = (match.round + 1, match.index ~/ 2);
    return !_started.contains(next);
  }

  String? start(int round, int index) {
    if (rounds[round][index].status != MatchStatus.ready) {
      return 'Pertandingan belum siap dimulai.';
    }
    _started.add((round, index));
    _active.add((round, index));
    return null;
  }

  String? cancel(int round, int index) {
    if (!_active.remove((round, index))) {
      return 'Pertandingan sedang tidak berlangsung.';
    }
    return null;
  }

  String? record(
    int round,
    int index,
    int winner,
    int? firstScore,
    int? secondScore,
  ) {
    final match = rounds[round][index];
    if (match.status != MatchStatus.active && !canCorrect(match)) {
      return 'Hasil hanya bisa dicatat setelah mulai atau dikoreksi sebelum babak berikutnya dimulai.';
    }
    if (winner != match.first && winner != match.second) {
      return 'Pilih pemenang dari peserta pertandingan ini.';
    }
    if ((firstScore ?? 0) < 0 || (secondScore ?? 0) < 0) {
      return 'Skor harus berupa bilangan bulat nonnegatif.';
    }
    _active.remove((round, index));
    _results[(round, index)] = (winner, firstScore, secondScore);
    return null;
  }
}
