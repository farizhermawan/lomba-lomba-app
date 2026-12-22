import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lomba_lomba/models/bracket.dart';

void main() {
  test("final memerlukan minimal dua peserta", () {
    // Arrange
    final participants = [1];

    // Act
    Bracket createBracket() => Bracket(participants);

    // Assert
    expect(createBracket, throwsArgumentError);
  });

  group('Bracket.record pada final', () {
    test('skor 1–0 tersimpan dan pemenang menjadi juara', () {
      // Arrange
      final bracket = Bracket([1, 2], random: Random(7));
      final finalist = bracket.rounds.single.single.first!;
      final startError = bracket.start(0, 0);

      // Act
      final error = bracket.record(0, 0, finalist, 1, 0);

      // Assert
      expect(startError, isNull);
      final match = bracket.rounds.single.single;
      expect(error, isNull);
      expect(match.status, MatchStatus.completed);
      expect(match.firstScore, 1);
      expect(match.secondScore, 0);
      expect(bracket.champion, finalist);
    });

    for (final scores in [(-1, 0), (0, -1)]) {
      test('skor $scores ditolak dan final tetap berlangsung', () {
        // Arrange
        final bracket = Bracket([1, 2], random: Random(7));
        final finalist = bracket.rounds.single.single.first!;
        final startError = bracket.start(0, 0);

        // Act
        final error = bracket.record(0, 0, finalist, scores.$1, scores.$2);

        // Assert
        expect(startError, isNull);
        expect(error, 'Skor harus berupa bilangan bulat nonnegatif.');
        expect(bracket.rounds.single.single.status, MatchStatus.active);
        expect(bracket.champion, isNull);
      });
    }

    test('peserta di luar final tidak bisa menjadi juara', () {
      // Arrange
      final bracket = Bracket([1, 2], random: Random(7));

      final startError = bracket.start(0, 0);

      // Act
      final error = bracket.record(0, 0, 99, null, null);

      // Assert
      expect(startError, isNull);
      expect(error, 'Pilih pemenang dari peserta pertandingan ini.');
      expect(bracket.rounds.single.single.status, MatchStatus.active);
      expect(bracket.champion, isNull);
    });
  });
}
