import 'package:characters/characters.dart';
import 'package:flutter/foundation.dart';

import '../models/bracket.dart';
import '../models/competition.dart';
import '../models/event.dart';
import '../models/participant.dart';
import '../repositories/event_repository.dart';

class EventViewModel extends ChangeNotifier {
  EventViewModel(this._repository);

  final EventRepository _repository;
  String _filter = 'Semua';

  String get filter => _filter;
  List<Event> get events => _repository.events;

  Event? event(int id) => _repository.event(id);

  Event? eventForTvCode(String code) {
    for (final event in events) {
      if (event.tvCode == code) return event;
    }
    return null;
  }

  void saveEvent(String name, DateTime date, String location, {int? id}) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return;
    _repository.saveEvent(trimmedName, date, location.trim(), id: id);
    notifyListeners();
  }

  void deleteEvent(int id) {
    _repository.deleteEvent(id);
    notifyListeners();
  }

  int competitionCount(int eventId) => _repository.competitions(eventId).length;

  Iterable<Competition> visibleCompetitions(int eventId) => _repository
      .competitions(eventId)
      .where((item) => _filter == 'Semua' || item.team == (_filter == 'Tim'));

  Competition? competition(int id) => _repository.competition(id);

  List<Participant> participants(int competitionId) =>
      _repository.participants(competitionId);

  List<Competition> competitions(int eventId) =>
      _repository.competitions(eventId);

  Bracket? bracket(int competitionId) => _repository.bracket(competitionId);

  bool participantsLocked(int competitionId) =>
      bracket(competitionId)?.locked ?? false;

  String? generateBracket(int competitionId) {
    if (participantsLocked(competitionId)) return 'Bagan sudah dikunci.';
    final ids = participants(competitionId).map((item) => item.id).toList();
    if (ids.length < 2) return 'Tambahkan minimal dua peserta atau tim.';
    _repository.saveBracket(competitionId, Bracket(ids));
    notifyListeners();
    return null;
  }

  String participantName(int competitionId, int? id) {
    for (final participant in participants(competitionId)) {
      if (participant.id == id) return participant.name;
    }
    return 'Menunggu peserta';
  }

  String? startMatch(int competitionId, BracketMatch match) => _changeMatch(
    competitionId,
    (bracket) => bracket.start(match.round, match.index),
  );

  String? cancelMatch(int competitionId, BracketMatch match) => _changeMatch(
    competitionId,
    (bracket) => bracket.cancel(match.round, match.index),
  );

  String? recordMatch(
    int competitionId,
    BracketMatch match,
    int winner,
    int? first,
    int? second,
  ) => _changeMatch(
    competitionId,
    (bracket) =>
        bracket.record(match.round, match.index, winner, first, second),
  );

  String? _changeMatch(int competitionId, String? Function(Bracket) change) {
    final current = bracket(competitionId);
    if (current == null) return 'Bagan belum tersedia.';
    final error = change(current);
    if (error == null) notifyListeners();
    return error;
  }

  void selectFilter(String filter) {
    _filter = filter;
    notifyListeners();
  }

  String? validateCompetition(int eventId, String? value, {int? id}) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Nama lomba wajib diisi';
    if (name.characters.length < 3) return 'Nama lomba minimal 3 karakter';
    if (name.characters.length > 60) return 'Nama lomba maksimal 60 karakter';
    if (_repository
        .competitions(eventId)
        .any(
          (item) =>
              item.id != id && item.name.toLowerCase() == name.toLowerCase(),
        )) {
      return 'Nama lomba sudah ada di acara ini';
    }
    return null;
  }

  String? validateParticipant(int competitionId, String? value, {int? id}) {
    final name = value?.trim() ?? '';
    final competitionItem = competition(competitionId);
    if (competitionItem == null) return 'Lomba sudah dihapus';
    final team = competitionItem.team;
    final label = team ? 'tim' : 'peserta';
    if (name.isEmpty) return 'Nama $label wajib diisi';
    if (name.characters.length > 60) return 'Nama $label maksimal 60 karakter';
    if (participants(competitionId).any(
      (item) => item.id != id && item.name.toLowerCase() == name.toLowerCase(),
    )) {
      return '${team ? 'Tim' : 'Peserta'} sudah terdaftar di lomba ini';
    }
    return null;
  }

  String? saveCompetition(int eventId, String name, bool team, {int? id}) {
    if (event(eventId) == null) return 'Acara sudah dihapus';
    if (id != null && competition(id) == null) return 'Lomba sudah dihapus';
    if (id != null && participantsLocked(id) && competition(id)?.team != team) {
      return 'Jenis peserta sudah dikunci.';
    }
    final error = validateCompetition(eventId, name, id: id);
    if (error != null) return error;
    if (id != null && competition(id)?.team != team) {
      _repository.clearBracket(id);
    }
    _repository.saveCompetition(eventId, name.trim(), team, id: id);
    if (id == null) _filter = 'Semua';
    notifyListeners();
    return null;
  }

  void deleteCompetition(int id) {
    _repository.deleteCompetition(id);
    notifyListeners();
  }

  String? saveParticipant(int competitionId, String name, {int? id}) {
    if (participantsLocked(competitionId)) {
      return 'Daftar peserta sudah dikunci.';
    }
    final error = validateParticipant(competitionId, name, id: id);
    if (error != null) return error;
    _repository.saveParticipant(competitionId, name.trim(), id: id);
    if (id == null) _repository.clearBracket(competitionId);
    notifyListeners();
    return null;
  }

  void deleteParticipant(int competitionId, int id) {
    if (participantsLocked(competitionId)) return;
    _repository.deleteParticipant(competitionId, id);
    _repository.clearBracket(competitionId);
    notifyListeners();
  }
}
