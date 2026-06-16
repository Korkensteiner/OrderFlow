import '../../../core/database/database_service.dart';
import '../../../core/database/database_tables.dart';
import '../../../shared/models/event.dart';

class EventRepository {
  EventRepository({DatabaseService? database})
    : _database = database ?? DatabaseService();

  final DatabaseService _database;

  Future<List<Event>> loadEvents() async {
    final rows = await _database.query(
      DatabaseTables.events,
      orderBy: 'start_date DESC, name COLLATE NOCASE ASC',
    );
    return List.unmodifiable(rows.map(Event.fromDatabase));
  }

  Future<Event?> loadEventById(String id) async {
    final rows = await _database.query(
      DatabaseTables.events,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return Event.fromDatabase(rows.first);
  }

  Future<void> saveEvent(Event event) async {
    await _database.insert(DatabaseTables.events, event.toDatabase());
  }
}
