import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lomba_lomba/models/bracket.dart';

Bracket completedSemifinals() {
  final bracket = Bracket([1, 2, 3, 4], random: Random(8));
  for (final match in bracket.rounds.first) {
    bracket.start(0, match.index);
    bracket.record(0, match.index, match.first!, null, null);
  }
  return bracket;
}

void main() {
  test(
    'setiap peserta masuk sekali dan peserta tanpa lawan lolos otomatis',
    () {
      // Arrange
      final groups = [
        for (var n = 2; n <= 33; n++) List.generate(n, (i) => i + 1),
      ];

      // Act
      final draws = [
        for (final ids in groups) Bracket(ids, random: Random(ids.length)),
      ];

      // Assert
      for (final (index, bracket) in draws.indexed) {
        final firstRound = bracket.rounds.first;
        final seeds = [
          for (final match in firstRound)
            ...[match.first, match.second].whereType<int>(),
        ];
        expect(seeds, unorderedEquals(groups[index]));
        expect(bracket.locked, isFalse);
        for (final match in firstRound.where((item) => item.second == null)) {
          expect(match.status, MatchStatus.bye);
          expect(match.winner, match.first);
        }
      }
    },
  );

  test('bagan dengan 2 sampai 33 peserta bisa dimainkan sampai ada juara', () {
    // Arrange
    final draws = [
      for (var n = 2; n <= 33; n++)
        Bracket(List.generate(n, (i) => i + 1), random: Random(n)),
    ];
    final errors = <String?>[];

    // Act
    for (final bracket in draws) {
      for (var r = 0; r < bracket.rounds.length; r++) {
        for (final match in bracket.rounds[r]) {
          if (match.status == MatchStatus.bye) continue;
          errors.add(bracket.start(r, match.index));
          errors.add(bracket.record(r, match.index, match.first!, null, null));
        }
      }
    }

    // Assert
    expect(errors, everyElement(isNull));
    for (final (index, bracket) in draws.indexed) {
      expect(bracket.champion, inInclusiveRange(1, index + 2));
    }
  });

  test('hasil ditolak sebelum pertandingan dimulai', () {
    // Arrange
    final bracket = Bracket([1, 2, 3, 4], random: Random(8));
    final player = bracket.rounds.first.first.first!;

    // Act
    final error = bracket.record(0, 0, player, null, null);

    // Assert
    expect(error, isNotNull);
    expect(bracket.rounds.first.first.status, MatchStatus.ready);
  });

  test('membatalkan pertandingan tidak membuka kunci peserta', () {
    // Arrange
    final bracket = Bracket([1, 2], random: Random(8));
    bracket.start(0, 0);

    // Act
    final error = bracket.cancel(0, 0);

    // Assert
    expect(error, isNull);
    expect(bracket.locked, isTrue);
    expect(bracket.rounds.first.single.status, MatchStatus.ready);
  });

  test('setelah dibatalkan pertandingan bisa dimulai lagi', () {
    // Arrange
    final bracket = Bracket([1, 2], random: Random(8));
    bracket.start(0, 0);
    bracket.cancel(0, 0);

    // Act
    final error = bracket.start(0, 0);

    // Assert
    expect(error, isNull);
    expect(bracket.rounds.first.single.status, MatchStatus.active);
  });

  test('pemenang pilihan panitia maju ke final saat skor seri', () {
    // Arrange
    final bracket = Bracket([1, 2, 3, 4], random: Random(8));
    final player = bracket.rounds.first.first.first!;
    bracket.start(0, 0);

    // Act
    final error = bracket.record(0, 0, player, 2, 2);

    // Assert
    expect(error, isNull);
    expect(bracket.rounds.last.single.first, player);
  });

  test('koreksi semifinal mengganti finalis sebelum final dimulai', () {
    // Arrange
    final bracket = completedSemifinals();
    final replacement = bracket.rounds.first.first.second!;

    // Act
    final error = bracket.record(0, 0, replacement, null, null);

    // Assert
    expect(error, isNull);
    expect(bracket.rounds.last.single.first, replacement);
  });

  test('koreksi semifinal ditolak setelah final dimulai', () {
    // Arrange
    final bracket = completedSemifinals();
    final semi = bracket.rounds.first.first;
    bracket.record(0, 0, semi.second!, null, null);
    final startError = bracket.start(1, 0);

    // Act
    final error = bracket.record(0, 0, semi.first!, null, null);

    // Assert
    expect(startError, isNull);
    expect(error, isNotNull);
    expect(bracket.rounds.last.single.first, semi.second);
  });

  test('koreksi hasil final mengganti juara', () {
    // Arrange
    final bracket = completedSemifinals();
    final match = bracket.rounds.last.single;
    bracket.start(1, 0);
    final firstError = bracket.record(1, 0, match.first!, null, null);
    final previousChampion = bracket.champion;

    // Act
    final error = bracket.record(1, 0, match.second!, null, null);

    // Assert
    expect(firstError, isNull);
    expect(previousChampion, match.first);
    expect(error, isNull);
    expect(bracket.champion, match.second);
  });
}
