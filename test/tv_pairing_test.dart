import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lomba_lomba/models/event.dart';
import 'package:lomba_lomba/pages/tv_code_dialog.dart';
import 'package:lomba_lomba/services/api.dart';

void main() {
  testWidgets('timer kode TV berjalan tiap detik meski polling terlambat', (
    tester,
  ) async {
    // Arrange
    final api = Api(
      token: 'test',
      client: MockClient(
        (_) async => http.Response(
          '{"id":"pair","status":"ready","code":"456789","remaining":120}',
          200,
        ),
      ),
    );
    addTearDown(api.close);
    await tester.pumpWidget(
      MaterialApp(
        home: TvCodeDialog(
          event: Event(1, 'Acara', DateTime(2027), ''),
          api: api,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Act
    final values = <String>[];
    for (var i = 0; i < 4; i++) {
      values.add(tester.widget<Text>(find.textContaining('Berlaku')).data!);
      await tester.pump(const Duration(seconds: 1));
    }

    // Assert
    expect(values, [
      'Berlaku 2:00',
      'Berlaku 1:59',
      'Berlaku 1:58',
      'Berlaku 1:57',
    ]);
  });

  testWidgets('respons terlambat tidak membuka lagi izin yang kedaluwarsa', (
    tester,
  ) async {
    // Arrange
    final api = Api(
      token: 'test',
      client: MockClient((request) async {
        if (request.method == 'POST') {
          return http.Response(
            '{"id":"a","status":"ready","code":"123456","remaining":3}',
            200,
          );
        }
        await Future<void>.delayed(const Duration(seconds: 2));
        return http.Response(
          '{"id":"a","status":"pending","confirmation":"9876","remaining":1}',
          200,
        );
      }),
    );
    addTearDown(api.close);
    await tester.pumpWidget(
      MaterialApp(
        home: TvCodeDialog(
          event: Event(1, 'Acara', DateTime(2027), ''),
          api: api,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Act
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('9876'), findsNothing);
    expect(find.text('Izinkan'), findsNothing);
    expect(find.text('Kode baru'), findsOneWidget);
    expect(find.text('Sesi TV berakhir.'), findsOneWidget);
  });

  testWidgets('memutus satu TV mempertahankan layar lain', (tester) async {
    // Arrange
    final screens = [
      {'id': 'one', 'label': 'TV 123ABC'},
      {'id': 'two', 'label': 'TV 456DEF'},
    ];
    final removed = <String>[];
    final api = Api(
      token: 'test',
      client: MockClient((req) async {
        if (req.method == 'DELETE') {
          removed.add(req.url.path);
          screens.removeAt(0);
        }
        return http.Response(
          jsonEncode({
            'status': 'ready',
            'id': 'new',
            'code': '123456',
            'remaining': 120,
            'screens': screens,
          }),
          200,
        );
      }),
    );
    addTearDown(api.close);
    await tester.pumpWidget(
      MaterialApp(
        home: TvCodeDialog(
          event: Event(1, 'Pekan Olahraga', DateTime(2027), ''),
          api: api,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text('Putuskan').first);
    await tester.pumpAndSettle();

    // Assert
    expect(removed, ['/api/events/1/tv/one']);
    expect(find.text('TV 123ABC'), findsNothing);
    expect(find.text('TV 456DEF'), findsOneWidget);
  });

  for (final approve in [true, false]) {
    testWidgets(
      'panitia ${approve ? "mengizinkan" : "menolak"} permintaan TV',
      (tester) async {
        // Arrange
        final requests = <http.Request>[];
        final api = Api(
          token: 'test',
          client: MockClient((req) async {
            requests.add(req);
            final result = switch (requests.length) {
              1 => {
                'status': 'ready',
                'id': 'abc',
                'code': '901234',
                'remaining': 120,
              },
              2 => {
                'status': 'pending',
                'id': 'abc',
                'confirmation': '4567',
                'remaining': 118,
              },
              _ => {
                'status': approve ? 'active' : 'closed',
                'screens': approve
                    ? [
                        {'id': 'abc', 'label': 'TV ABCDEF'},
                      ]
                    : [],
              },
            };
            return http.Response(jsonEncode(result), 200);
          }),
        );
        addTearDown(api.close);
        await tester.pumpWidget(
          MaterialApp(
            home: TvCodeDialog(
              event: Event(1, 'Pekan Olahraga', DateTime(2027), ''),
              api: api,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        final confirmation = find.text('4567').evaluate().length;

        // Act
        await tester.tap(find.text(approve ? 'Izinkan' : 'Tolak'));
        await tester.pumpAndSettle();

        // Assert
        expect(confirmation, 1);
        expect(requests.last.url.path, '/api/events/1/tv/abc');
        expect(requests.last.method, approve ? 'POST' : 'DELETE');
        if (approve) {
          expect(jsonDecode(requests.last.body), {'confirmation': '4567'});
        }
        expect(find.text(approve ? 'Tambah TV' : 'Kode baru'), findsOneWidget);
        expect(find.text('901234'), findsNothing);
      },
    );
  }
}
