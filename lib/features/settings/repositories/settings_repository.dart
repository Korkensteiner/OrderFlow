import '../../../core/database/database_service.dart';
import '../../../core/database/database_tables.dart';

class SettingsRepository {
  SettingsRepository({DatabaseService? database})
    : _database = database ?? DatabaseService();

  final DatabaseService _database;

  Future<String?> getValue(String key) async {
    final rows = await _database.query(
      DatabaseTables.settings,
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return rows.first['value'] as String;
  }

  Future<Map<String, String>> getAll() async {
    final rows = await _database.query(DatabaseTables.settings);
    return {
      for (final row in rows) row['key'] as String: row['value'] as String,
    };
  }

  Future<void> setValue(String key, String value) async {
    await _database.insert(DatabaseTables.settings, {
      'key': key,
      'value': value,
    });
  }
}
