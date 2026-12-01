import 'package:flutter_test/flutter_test.dart';
import 'package:lomba_lomba/repositories/event_repository.dart';
import 'package:lomba_lomba/viewmodels/event_view_model.dart';

void main() {
  test('edits preserve relationships and deleting an event cascades only within it', () {
    final model = EventViewModel(EventRepository());
    addTearDown(model.dispose);
    model.saveEvent('Acara Kantor', DateTime(2027, 8, 17), 'Kantor');
    final eventId = model.events.last.id;
    expect(model.saveCompetition(eventId, 'Balap Karung', false), isNull);
    final competition = model.visibleCompetitions(eventId).single;
    expect(model.saveParticipant(competition.id, 'Andi'), isNull);
    final participant = model.participants(competition.id).single;

    expect(
      model.saveCompetition(
        eventId,
        'Balap Kelereng',
        false,
        id: competition.id,
      ),
      isNull,
    );
    expect(model.participants(competition.id).single.id, participant.id);
    expect(
      model.saveParticipant(competition.id, 'Rizki', id: participant.id),
      isNull,
    );
    expect(model.participants(competition.id).single.name, 'Rizki');
    model.deleteParticipant(competition.id, participant.id);
    expect(model.participants(competition.id), isEmpty);
    expect(model.saveParticipant(competition.id, 'Naya'), isNull);

    model.deleteEvent(eventId);
    expect(model.competition(competition.id), isNull);
    expect(model.participants(competition.id), isEmpty);
    expect(model.competitionCount(0), 2);
  });
}
