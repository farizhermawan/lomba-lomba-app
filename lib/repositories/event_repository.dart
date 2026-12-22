import '../models/bracket.dart';
import '../models/competition.dart';
import '../models/event.dart';
import '../models/participant.dart';

class EventRepository {
  EventRepository() {
    _loadCompetition(1, ['Dimas', 'Budi', 'Ayu', 'Citra'], finished: true);
    _loadCompetition(2, [
      'Rajawali',
      'Merpati',
      'Elang',
      'Garuda',
    ], finished: false);
  }

  EventRepository.beforeRegistration();

  EventRepository.empty() {
    _clear();
  }

  void _clear() {
    _events.clear();
    _eventIds.clear();
    _competitions.clear();
  }

  EventRepository.fromServer(Map<String, dynamic> data) {
    _clear();
    for (final row in data['events'] as List) {
      final id = row['id'] as int;
      _events[id] = Event(
        id,
        row['name'],
        DateTime.parse(row['date']),
        row['location'],
      );
    }
    for (final row in data['competitions'] as List) {
      final id = row['id'] as int;
      _eventIds[id] = row['event_id'];
      _competitions[id] = Competition(row['name'], row['team'], id: id);
      if (row['bracket'] != null) {
        _brackets[id] = Bracket.fromServer(row['bracket']);
      }
    }
    for (final row in data['participants'] as List) {
      saveParticipant(row['competition_id'], row['name'], id: row['id']);
    }
  }

  void _loadCompetition(int id, List<String> names, {required bool finished}) {
    for (final name in names) {
      saveParticipant(id, name);
    }
    final slots = participants(id).map((player) => player.id).toList();
    final bracket = Bracket.seeded(slots);
    bracket.start(0, 0);
    bracket.record(0, 0, slots[0], 2, 0);
    bracket.start(0, 1);
    bracket.record(0, 1, slots[2], 2, 1);
    bracket.start(1, 0);
    if (finished) {
      bracket.record(1, 0, slots[0], 2, 0);
    }
    saveBracket(id, bracket);
  }

  final _events = {
    0: Event(0, 'Pekan Olahraga', DateTime(2027, 8, 17), 'Lapangan Merdeka'),
  };
  final _eventIds = {1: 0, 2: 0};
  final _competitions = {
    1: const Competition('Balap Karung', false, id: 1),
    2: const Competition('Tarik Tambang', true, id: 2),
  };
  final _participants = <int, Map<int, Participant>>{};
  final _brackets = <int, Bracket>{};
  int _nextId = 3;

  Bracket? bracket(int competitionId) => _brackets[competitionId];

  void saveBracket(int competitionId, Bracket bracket) =>
      _brackets[competitionId] = bracket;

  void clearBracket(int competitionId) => _brackets.remove(competitionId);

  List<Event> get events => List.unmodifiable(_events.values);

  Event? event(int id) => _events[id];

  void saveEvent(String name, DateTime date, String location, {int? id}) {
    final key = id ?? _nextId++;
    _events[key] = Event(key, name, date, location);
  }

  void deleteEvent(int id) {
    for (final competition in competitions(id)) {
      deleteCompetition(competition.id);
    }
    _events.remove(id);
  }

  List<Competition> competitions(int eventId) => List.unmodifiable(
    _competitions.values.where((item) => _eventIds[item.id] == eventId),
  );

  Competition? competition(int id) => _competitions[id];

  List<Participant> participants(int competitionId) =>
      List.unmodifiable(_participants[competitionId]?.values ?? const []);

  void saveCompetition(int eventId, String name, bool team, {int? id}) {
    final key = id ?? _nextId++;
    _eventIds[key] = eventId;
    _competitions[key] = Competition(name, team, id: key);
  }

  void deleteCompetition(int id) {
    _eventIds.remove(id);
    _competitions.remove(id);
    _participants.remove(id);
    clearBracket(id);
  }

  void saveParticipant(int competitionId, String name, {int? id}) {
    final key = id ?? _nextId++;
    final entries = _participants.putIfAbsent(competitionId, () => {});
    entries[key] = Participant(key, name);
  }

  void deleteParticipant(int competitionId, int id) {
    _participants[competitionId]?.remove(id);
  }
}
