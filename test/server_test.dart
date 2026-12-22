import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lomba_lomba/models/bracket.dart';
import 'package:lomba_lomba/repositories/event_repository.dart';
import 'package:lomba_lomba/services/api.dart';
import 'package:lomba_lomba/viewmodels/event_view_model.dart';

void main() {
  test('bagan server mempertahankan bye, hasil dan final aktif', () {
    // Arrange
    final data = {
      'rounds': [
        [
          {'first': 9, 'second': null, 'status': 'bye', 'winner': 9},
          {
            'first': 8,
            'second': 4,
            'winner': 4,
            'status': 'completed',
            'started': true,
            'first_score': 0,
            'second_score': 1,
          },
        ],
        [
          {'first': 9, 'second': 4, 'started': true, 'status': 'active'},
        ],
      ],
    };

    // Act
    final bracket = Bracket.fromServer(data);

    // Assert
    final semi = bracket.rounds.first.last;
    final last = bracket.rounds.last.single;
    expect(bracket.locked, isTrue);
    expect(bracket.canCorrect(semi), isFalse);
    expect(semi.secondScore, 1);
    expect(last.first, 9);
    expect(last.second, 4);
    expect(last.status, MatchStatus.active);
  });

  test('kegagalan menyimpan acara tidak mengubah daftar di HP', () async {
    // Arrange
    final client = MockClient(
      (request) async =>
          http.Response(jsonEncode({'message': 'Data tidak valid'}), 422),
    );
    final model = EventViewModel(
      EventRepository.empty(),
      api: Api(token: 'local-test', client: client),
    );
    addTearDown(model.dispose);

    // Act
    final error = await model.saveEvent('Uji', DateTime(2027), '');

    // Assert
    expect(error, 'Data tidak valid');
    expect(model.events, isEmpty);
    expect(model.busy, isFalse);
  });

  test('sesi yang dicabut mengembalikan pengguna ke login', () async {
    // Arrange
    var expired = false;
    final client = MockClient((request) async => http.Response('{}', 401));
    final model = EventViewModel(
      EventRepository.empty(),
      api: Api(token: 'expired', client: client),
      onExpired: () => expired = true,
    );
    addTearDown(model.dispose);

    // Act
    final error = await model.refresh();

    // Assert
    expect(expired, isTrue);
    expect(error, isNotNull);
    expect(model.busy, isFalse);
  });
}
