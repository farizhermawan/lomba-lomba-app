import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lomba_lomba/models/bracket.dart';

void main() {
  test('every participant is seeded once with automatic byes', () {
    for (var count = 2; count <= 33; count++) {
      final ids = List.generate(count, (index) => index + 1);
      final bracket = Bracket(ids, random: Random(count));
      final firstRound = bracket.rounds.first;
      final seeds = [
        for (final match in firstRound)
          ...[match.first, match.second].whereType<int>(),
      ];
      expect(seeds, unorderedEquals(ids));
      expect(bracket.locked, isFalse);
      for (final match in firstRound.where((item) => item.second == null)) {
        expect(match.status, MatchStatus.bye);
        expect(match.winner, match.first);
      }
      for (final round in bracket.rounds) {
        for (final previous in round) {
          final match = bracket.rounds[previous.round][previous.index];
          if (match.status == MatchStatus.bye) continue;
          expect(bracket.start(match.round, match.index), isNull);
          expect(
            bracket.record(match.round, match.index, match.first!, null, null),
            isNull,
          );
        }
      }
      expect(ids, contains(bracket.champion));
    }
  });

  test(
    'correction changes the next slot before play and updates the champion',
    () {
      final bracket = Bracket([1, 2, 3, 4], random: Random(8));
      final first = bracket.rounds.first.first;
      final second = bracket.rounds.first.last;
      expect(bracket.record(0, 0, first.first!, null, null), isNotNull);
      expect(bracket.start(0, 0), isNull);
      expect(bracket.cancel(0, 0), isNull);
      expect(bracket.locked, isTrue);
      expect(bracket.start(0, 0), isNull);
      expect(bracket.start(0, 1), isNull);
      expect(bracket.record(0, 0, first.first!, 2, 2), isNull);
      expect(bracket.record(0, 1, second.first!, null, null), isNull);
      expect(bracket.record(0, 0, first.second!, null, null), isNull);
      expect(bracket.rounds.last.single.first, first.second);
      expect(bracket.start(1, 0), isNull);
      expect(bracket.record(0, 0, first.first!, null, null), isNotNull);
      expect(bracket.record(1, 0, first.second!, null, null), isNull);
      expect(bracket.champion, first.second);
      expect(bracket.record(1, 0, second.first!, null, null), isNull);
      expect(bracket.champion, second.first);
    },
  );
}
