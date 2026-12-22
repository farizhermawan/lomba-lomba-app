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
  for (final email in ['ayu@example.invalid', null]) {
    testWidgets(
      'profil panitia ${email == null ? "tanpa email" : "dengan email"}',
      (tester) async {
        // Arrange
        final client = MockClient(
          (_) async => http.Response(
            jsonEncode({
              'organizer': 'Ayu Wulandari',
              'organizer_email': email,
              'events': [],
              'competitions': [],
              'participants': [],
            }),
            200,
          ),
        );
        final model = EventViewModel(
          EventRepository.empty(),
          api: Api(token: 'test', client: client),
        );
        addTearDown(model.dispose);
        await model.refresh();
        await tester.pumpWidget(
          ChangeNotifierProvider<EventViewModel?>.value(
            value: model,
            child: MaterialApp(home: EventsPage(onLogout: () {})),
          ),
        );

        // Act
        await tester.tap(find.byTooltip('Profil'));
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('Ayu Wulandari'), findsOneWidget);
        expect(find.text('Acara saya'), findsNothing);
        expect(find.text('Keluar'), findsOneWidget);
        if (email != null) {
          expect(find.text(email), findsOneWidget);
        } else {
          expect(find.byType(SelectableText), findsNothing);
        }
      },
    );
  }
}
