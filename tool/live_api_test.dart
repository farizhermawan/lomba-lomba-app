import 'dart:io';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lomba_lomba/repositories/event_repository.dart';
import 'package:lomba_lomba/services/api.dart';
import 'package:lomba_lomba/viewmodels/event_view_model.dart';

void main() {
  test('Flutter menyimpan hasil di Laravel dan TV membaca juara', () async {
    // Arrange
    const origin = 'http://127.0.0.1:8000';
    final ticket = await Process.run('php', [
      'artisan',
      'demo:ticket',
    ], workingDirectory: '../lomba-lomba-backend');
    final parts = (ticket.stdout as String).trim().split('.');
    final exchange = Api(token: '', origin: origin);
    addTearDown(exchange.close);
    final payload = {'code': parts.first, 'verifier': parts.last};
    final unauthenticated = isA<ApiFailure>().having(
      (e) => e.status,
      'status',
      401,
    );
    await expectLater(
      exchange.send('POST', 'auth/exchange', {
        ...payload,
        'verifier': 'a' * 64,
      }),
      throwsA(unauthenticated),
    );
    final result = await exchange.send('POST', 'auth/exchange', payload);
    final api = Api(token: result['token'], origin: origin);
    final model = EventViewModel(EventRepository.empty(), api: api);
    addTearDown(model.dispose);
    final title = 'Uji Flutter ${DateTime.now().microsecondsSinceEpoch}';
    int? eventId;
    try {
      await expectLater(
        exchange.send('POST', 'auth/exchange', payload),
        throwsA(unauthenticated),
      );
      expect(await model.refresh(), isNull);
      expect(
        await model.saveEvent(title, DateTime(2027, 8, 17), 'Lapangan'),
        isNull,
      );
      final event = model.events.singleWhere((e) => e.name == title);
      eventId = event.id;
      expect(await model.saveCompetition(event.id, 'Lari', false), isNull);
      final id = model.competitions(event.id).single.id;
      expect(
        await model.saveCompetition(event.id, 'Lari 100 m', false, id: id),
        isNull,
      );
      for (final name in ['Ayu', 'Andi', 'Citra']) {
        expect(await model.saveParticipant(id, name), isNull);
      }
      final first = model.participants(id).first;
      expect(await model.saveParticipant(id, 'Rani', id: first.id), isNull);
      expect(await model.generateBracket(id), isNull);
      final semi = model.bracket(id)!.rounds.first.last;
      expect(await model.startMatch(id, semi), isNull);
      expect(await model.cancelMatch(id, semi), isNull);
      expect(model.bracket(id)!.locked, isTrue);
      expect(await model.startMatch(id, semi), isNull);
      expect(await model.recordMatch(id, semi, semi.first!, 1, 0), isNull);
      final finalMatch = model.bracket(id)!.rounds.last.single;
      expect(await model.startMatch(id, finalMatch), isNull);
      final winner = finalMatch.second!;
      final name = model.participantName(id, winner);

      // Act
      final error = await model.recordMatch(id, finalMatch, winner, 0, 2);
      final reload = await model.refresh();
      final invite = await api.send('POST', 'events/$eventId/tv');
      final pairing = 'events/$eventId/tv/${invite['id']}';
      final tvUrl = Uri.parse('$origin/tv');
      final pair = await http.post(
        Uri.parse('$origin/tv/pair'),
        headers: {'X-TV-Action': 'pair', 'Content-Type': 'application/json'},
        body: jsonEncode({'code': invite['code']}),
      );
      expect(pair.statusCode, 200);
      final headers = {'Cookie': pair.headers['set-cookie']!.split(';').first};
      final waiting = await http.get(tvUrl, headers: headers);
      final status = await api.send('GET', pairing);
      expect(waiting.body, isNot(contains(title)));
      expect(waiting.body, contains(status['confirmation']));
      await api.send('POST', pairing, {'confirmation': status['confirmation']});
      final tv = await http.get(tvUrl, headers: headers);
      await api.send('DELETE', pairing);
      expect(
        (await http.get(tvUrl, headers: headers)).body,
        isNot(contains(title)),
      );

      // Assert
      expect(error, isNull);
      expect(reload, isNull);
      expect(model.bracket(id)!.champion, winner);
      expect(tv.statusCode, 200);
      expect(tv.body, contains('Juara · $name'));
    } finally {
      if (eventId != null) expect(await model.deleteEvent(eventId), isNull);
      await api.send('POST', 'auth/logout');
      await expectLater(api.send('GET', 'events'), throwsA(unauthenticated));
    }
  });
}
