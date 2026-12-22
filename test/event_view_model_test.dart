import 'package:flutter_test/flutter_test.dart';
import 'package:lomba_lomba/repositories/event_repository.dart';
import 'package:lomba_lomba/viewmodels/event_view_model.dart';

void main() {
  Future<EventViewModel> createModel() async {
    final model = EventViewModel(EventRepository());
    addTearDown(model.dispose);
    await model.saveEvent('Acara Kantor', DateTime(2027, 8, 17), 'Kantor');
    return model;
  }

  test('lomba baru masuk ke acara yang dipilih', () async {
    // Arrange
    final model = await createModel();
    final eventId = model.events.last.id;

    // Act
    final error = await model.saveCompetition(eventId, 'Balap Karung', false);

    // Assert
    expect(error, isNull);
    expect(model.visibleCompetitions(eventId).single.name, 'Balap Karung');
  });

  Future<EventViewModel> withCompetition() async {
    final model = await createModel();
    await model.saveCompetition(model.events.last.id, 'Balap Karung', false);
    return model;
  }

  test('Andi terdaftar di Balap Karung', () async {
    // Arrange
    final model = await withCompetition();
    final eventId = model.events.last.id;
    final id = model.visibleCompetitions(eventId).single.id;

    // Act
    final error = await model.saveParticipant(id, 'Andi');

    // Assert
    expect(error, isNull);
    expect(model.participants(id).single.name, 'Andi');
  });

  test('mengganti nama lomba tidak mengubah peserta', () async {
    // Arrange
    final model = await withCompetition();
    final eventId = model.events.last.id;
    final id = model.visibleCompetitions(eventId).single.id;
    await model.saveParticipant(id, 'Andi');
    final participantId = model.participants(id).single.id;

    // Act
    final error = await model.saveCompetition(
      eventId,
      'Balap Kelereng',
      false,
      id: id,
    );

    // Assert
    expect(error, isNull);
    expect(model.competition(id)!.name, 'Balap Kelereng');
    expect(model.participants(id).single.id, participantId);
  });

  test('mengedit nama peserta mempertahankan ID', () async {
    // Arrange
    final model = await withCompetition();
    final eventId = model.events.last.id;
    final id = model.visibleCompetitions(eventId).single.id;
    await model.saveParticipant(id, 'Andi');
    final participantId = model.participants(id).single.id;

    // Act
    final error = await model.saveParticipant(id, 'Rizki', id: participantId);

    // Assert
    expect(error, isNull);
    expect(model.participants(id).single.name, 'Rizki');
    expect(model.participants(id).single.id, participantId);
  });

  test('menghapus peserta dari lomba', () async {
    // Arrange
    final model = await withCompetition();
    final eventId = model.events.last.id;
    final id = model.visibleCompetitions(eventId).single.id;
    await model.saveParticipant(id, 'Andi');
    final participantId = model.participants(id).single.id;

    // Act
    await model.deleteParticipant(id, participantId);

    // Assert
    expect(model.participants(id), isEmpty);
  });

  test('peserta baru bisa masuk setelah peserta lama dihapus', () async {
    // Arrange
    final model = await withCompetition();
    final eventId = model.events.last.id;
    final id = model.visibleCompetitions(eventId).single.id;
    await model.saveParticipant(id, 'Andi');
    final participantId = model.participants(id).single.id;
    await model.deleteParticipant(id, participantId);

    // Act
    final error = await model.saveParticipant(id, 'Naya');

    // Assert
    expect(error, isNull);
    expect(model.participants(id).single.name, 'Naya');
  });

  test(
    'menghapus acara hanya menghapus lomba dan peserta di acara itu',
    () async {
      // Arrange
      final model = await withCompetition();
      final eventId = model.events.last.id;
      final id = model.visibleCompetitions(eventId).single.id;
      await model.saveParticipant(id, 'Andi');

      // Act
      await model.deleteEvent(eventId);

      // Assert
      expect(model.event(eventId), isNull);
      expect(model.competition(id), isNull);
      expect(model.participants(id), isEmpty);
      expect(model.competitionCount(0), 2);
    },
  );
}
