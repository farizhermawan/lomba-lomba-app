import 'package:flutter_test/flutter_test.dart';
import 'package:lomba_lomba/models/bracket.dart';
import 'package:lomba_lomba/repositories/event_repository.dart';

void main() {
  test('data awal sesuai dengan pertandingan Pekan Olahraga', () {
    // Arrange
    final repository = EventRepository();
    final event = repository.events.single;
    final contests = repository.competitions(event.id);

    // Act
    final results = <String>[];
    for (final contest in contests) {
      final names = {
        for (final p in repository.participants(contest.id)) p.id: p.name,
      };
      final bracket = repository.bracket(contest.id)!;
      for (final round in bracket.rounds) {
        for (final match in round) {
          final score = match.status == MatchStatus.active
              ? 'aktif'
              : '${match.firstScore}-${match.secondScore}';
          results.add('${names[match.first]} $score ${names[match.second]}');
        }
      }
      results.add(names[bracket.champion] ?? 'Belum ada juara');
    }

    // Assert
    expect(event.name, 'Pekan Olahraga');
    expect(event.location, 'Lapangan Merdeka');
    expect(event.date, DateTime(2027, 8, 17));
    expect(contests.map((c) => c.name), ['Balap Karung', 'Tarik Tambang']);
    expect(results, [
      'Dimas 2-0 Budi',
      'Ayu 2-1 Citra',
      'Dimas 2-0 Ayu',
      'Dimas',
      'Rajawali 2-0 Merpati',
      'Elang 2-1 Garuda',
      'Rajawali aktif Elang',
      'Belum ada juara',
    ]);
  });
}
