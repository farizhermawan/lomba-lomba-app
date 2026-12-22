import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lomba_lomba/pages/events_page.dart';
import 'package:lomba_lomba/repositories/event_repository.dart';
import 'package:lomba_lomba/services/api.dart';
import 'package:lomba_lomba/viewmodels/event_view_model.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('beranda kosong mengarahkan panitia ke form acara pertama', (
    tester,
  ) async {
    // Arrange
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final model = EventViewModel(EventRepository.empty());
    addTearDown(model.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<EventViewModel?>.value(
        value: model,
        child: MaterialApp(home: EventsPage(onLogout: () {})),
      ),
    );
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text('Buat acara'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('Tambah acara'), findsOneWidget);
    expect(find.byType(TextFormField), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  for (final empty in [true, false]) {
    testWidgets(
      'tarik daftar acara ${empty ? "kosong" : "terisi"} untuk memperbarui data',
      (tester) async {
        // Arrange
        var calls = 0;
        final client = MockClient((request) async {
          calls++;
          return http.Response(
            jsonEncode({
              'events': [
                {
                  'id': 42,
                  'name': 'Pekan Seni',
                  'date': '2027-08-17',
                  'location': 'Aula',
                },
              ],
              'competitions': [],
              'participants': [],
            }),
            200,
          );
        });
        final model = EventViewModel(
          empty ? EventRepository.empty() : EventRepository(),
          api: Api(token: 'test', client: client),
        );
        addTearDown(model.dispose);
        await tester.pumpWidget(
          ChangeNotifierProvider<EventViewModel?>.value(
            value: model,
            child: MaterialApp(home: EventsPage(onLogout: () {})),
          ),
        );

        // Act
        await tester.drag(find.byType(ListView), const Offset(0, 350));
        await tester.pumpAndSettle();

        // Assert
        expect(calls, 1);
        expect(find.byType(FloatingActionButton), findsNothing);
        expect(find.text('Buat acara pertamamu'), findsNothing);
        expect(find.text('Tambah acara'), findsOneWidget);
        expect(find.text('Pekan Seni'), findsOneWidget);
        expect(find.byIcon(Icons.refresh), findsNothing);
        expect(find.byTooltip('Profil'), findsOneWidget);
      },
    );
  }
}
