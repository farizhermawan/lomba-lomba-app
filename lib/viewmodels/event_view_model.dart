import 'package:characters/characters.dart';
import 'package:flutter/foundation.dart';

import '../models/bracket.dart';
import '../services/api.dart';
import '../models/competition.dart';
import '../models/event.dart';
import '../models/participant.dart';
import '../repositories/event_repository.dart';

class EventViewModel extends ChangeNotifier {
  EventViewModel(this._repository, {this.api, this.onExpired});

  EventRepository _repository;
  final Api? api;
  final VoidCallback? onExpired;
  String organizer = 'Panitia';
  String? organizerEmail;
  bool busy = false;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    api?.close();
    super.dispose();
  }

  Future<String?> refresh() => _sync('GET', 'events');

  Future<String?> _sync(
    String method,
    String path, [
    Map<String, dynamic>? data,
  ]) async {
    if (busy) return 'Tunggu proses sebelumnya selesai.';
    busy = true;
    notifyListeners();
    try {
      final response = await api!.send(method, path, data);
      if (_disposed) return null;
      _repository = EventRepository.fromServer(response);
      organizer = response['organizer'] ?? 'Panitia';
      organizerEmail = response['organizer_email'] as String?;
      if (method == 'POST' && path.endsWith('/competitions')) _filter = 'Semua';
      return null;
    } on ApiFailure catch (error) {
      if (error.status == 401 && !_disposed) onExpired?.call();
      return error.message;
    } catch (_) {
      return 'Data dari server tidak bisa dibaca.';
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<String?> _save(String path, int? id, Map<String, dynamic> data) =>
      _sync(id == null ? 'POST' : 'PUT', id == null ? path : '$path/$id', data);
  String _filter = 'Semua';

  String get filter => _filter;
  List<Event> get events => _repository.events;

  Event? event(int id) => _repository.event(id);

  Future<String?> saveEvent(
    String name,
    DateTime date,
    String location, {
    int? id,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return null;
    if (api != null) {
      return _save('events', id, {
        'name': trimmedName,
        'date': date.toIso8601String().split('T').first,
        'location': location.trim(),
      });
    }
    _repository.saveEvent(trimmedName, date, location.trim(), id: id);
    notifyListeners();
    return null;
  }

  Future<String?> deleteEvent(int id) async {
    if (api != null) return _sync('DELETE', 'events/$id');
    _repository.deleteEvent(id);
    notifyListeners();
    return null;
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

  Future<String?> generateBracket(int competitionId) async {
    if (participantsLocked(competitionId)) return 'Bagan sudah dikunci.';
    final ids = participants(competitionId).map((item) => item.id).toList();
    if (ids.length < 2) return 'Tambahkan minimal dua peserta atau tim.';
    if (api != null) {
      return _sync('POST', 'competitions/$competitionId/bracket');
    }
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

  Future<String?> startMatch(int competitionId, BracketMatch match) =>
      api != null
      ? _sync(
          'POST',
          'competitions/$competitionId/matches/${match.round}/${match.index}/start',
        )
      : _changeMatch(
          competitionId,
          (bracket) => bracket.start(match.round, match.index),
        );

  Future<String?> cancelMatch(int competitionId, BracketMatch match) =>
      api != null
      ? _sync(
          'POST',
          'competitions/$competitionId/matches/${match.round}/${match.index}/cancel',
        )
      : _changeMatch(
          competitionId,
          (bracket) => bracket.cancel(match.round, match.index),
        );

  Future<String?> recordMatch(
    int competitionId,
    BracketMatch match,
    int winner,
    int? first,
    int? second,
  ) => api != null
      ? _sync(
          'POST',
          'competitions/$competitionId/matches/${match.round}/${match.index}/result',
          {'winner': winner, 'first_score': first, 'second_score': second},
        )
      : _changeMatch(
          competitionId,
          (bracket) =>
              bracket.record(match.round, match.index, winner, first, second),
        );

  Future<String?> _changeMatch(
    int competitionId,
    String? Function(Bracket) change,
  ) async {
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

  Future<String?> saveCompetition(
    int eventId,
    String name,
    bool team, {
    int? id,
  }) async {
    if (event(eventId) == null) return 'Acara sudah dihapus';
    if (id != null && competition(id) == null) return 'Lomba sudah dihapus';
    if (id != null && participantsLocked(id) && competition(id)?.team != team) {
      return 'Jenis peserta sudah dikunci.';
    }
    final error = validateCompetition(eventId, name, id: id);
    if (error != null) return error;
    if (api != null) {
      return _save('events/$eventId/competitions', id, {
        'name': name.trim(),
        'team': team,
      });
    }
    if (id != null && competition(id)?.team != team) {
      _repository.clearBracket(id);
    }
    _repository.saveCompetition(eventId, name.trim(), team, id: id);
    if (id == null) _filter = 'Semua';
    notifyListeners();
    return null;
  }

  Future<String?> deleteCompetition(int id) async {
    if (api != null) return _sync('DELETE', 'competitions/$id');
    _repository.deleteCompetition(id);
    notifyListeners();
    return null;
  }

  Future<String?> saveParticipant(
    int competitionId,
    String name, {
    int? id,
  }) async {
    if (participantsLocked(competitionId)) {
      return 'Daftar peserta sudah dikunci.';
    }
    final error = validateParticipant(competitionId, name, id: id);
    if (error != null) return error;
    if (api != null) {
      return _save('competitions/$competitionId/participants', id, {
        'name': name.trim(),
      });
    }
    _repository.saveParticipant(competitionId, name.trim(), id: id);
    if (id == null) _repository.clearBracket(competitionId);
    notifyListeners();
    return null;
  }

  Future<String?> deleteParticipant(int competitionId, int id) async {
    if (participantsLocked(competitionId)) return null;
    if (api != null) return _sync('DELETE', 'participants/$id');
    _repository.deleteParticipant(competitionId, id);
    _repository.clearBracket(competitionId);
    notifyListeners();
    return null;
  }
}
