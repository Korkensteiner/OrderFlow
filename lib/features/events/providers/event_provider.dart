import 'package:flutter/foundation.dart';

import '../../../shared/models/event.dart';
import '../../settings/providers/settings_provider.dart';
import '../repositories/event_repository.dart';

class EventProvider extends ChangeNotifier {
  EventProvider({EventRepository? repository}) : _repository = repository;

  EventRepository? _repository;
  SettingsProvider? _settings;
  List<Event> _events = const [];
  String? _currentEventId;

  List<Event> get events => _events;
  String? get currentEventId => _currentEventId;
  EventRepository get repository => _requireRepository();
  Event? get currentEvent {
    final id = _currentEventId;
    if (id == null) {
      return null;
    }
    for (final event in _events) {
      if (event.id == id) {
        return event;
      }
    }
    return null;
  }

  void initialize(EventRepository repository) {
    _repository = repository;
  }

  void attachSettings(SettingsProvider settings) {
    _settings = settings;
    _currentEventId = settings.currentEventId;
  }

  Future<void> loadEvents() async {
    final repository = _requireRepository();
    _events = await repository.loadEvents();
    final selectedId = _settings?.currentEventId;
    if (selectedId != null && _events.any((event) => event.id == selectedId)) {
      _currentEventId = selectedId;
    } else if (_currentEventId != null &&
        _events.any((event) => event.id == _currentEventId)) {
      // Keep current selection.
    } else {
      _currentEventId = _events.isEmpty ? null : _events.first.id;
      if (_currentEventId != null) {
        await _settings?.update(currentEventId: _currentEventId);
      }
    }
    notifyListeners();
  }

  Future<void> selectEvent(String eventId) async {
    _currentEventId = eventId;
    await _settings?.update(currentEventId: eventId);
    notifyListeners();
  }

  Future<void> createEvent(Event event) async {
    await _requireRepository().saveEvent(event);
    await loadEvents();
    await selectEvent(event.id);
  }

  EventRepository _requireRepository() {
    final repository = _repository;
    if (repository == null) {
      throw StateError('EventRepository is not initialized.');
    }
    return repository;
  }
}
