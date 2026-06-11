import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'database_migrations.dart';

class DatabaseService {
  factory DatabaseService() => instance;

  DatabaseService._() : _databasePath = null;

  DatabaseService.inMemory() : _databasePath = inMemoryDatabasePath;

  static final DatabaseService instance = DatabaseService._();

  static const _databaseName = 'orderflow.db';
  static var _isFfiInitialized = false;

  final String? _databasePath;
  Database? _database;

  bool get isOpen => _database?.isOpen ?? false;
  Database get database {
    final db = _database;
    if (db == null || !db.isOpen) {
      throw StateError('Database is not open. Call open() first.');
    }
    return db;
  }

  Future<Database> open() async {
    final existing = _database;
    if (existing != null && existing.isOpen) {
      return existing;
    }

    if (!_isFfiInitialized) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      _isFfiInitialized = true;
    }

    final databasesPath = await databaseFactory.getDatabasesPath();
    final databasePath =
        _databasePath ?? path.join(databasesPath, _databaseName);
    _database = await databaseFactory.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(
        version: DatabaseMigrations.currentVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          final batch = db.batch();
          for (final statement in DatabaseMigrations.statements) {
            batch.execute(statement);
          }
          await batch.commit(noResult: true);
        },
      ),
    );
    return _database!;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Future<int> insert(String table, Map<String, Object?> values) async {
    final db = await open();
    return db.insert(
      table,
      values,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> update(
    String table,
    Map<String, Object?> values, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final db = await open();
    return db.update(table, values, where: where, whereArgs: whereArgs);
  }

  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final db = await open();
    return db.delete(table, where: where, whereArgs: whereArgs);
  }

  Future<List<Map<String, Object?>>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) async {
    final db = await open();
    return db.query(
      table,
      distinct: distinct,
      columns: columns,
      where: where,
      whereArgs: whereArgs,
      groupBy: groupBy,
      having: having,
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    );
  }

  Future<T> transaction<T>(Future<T> Function(Transaction txn) action) async {
    final db = await open();
    return db.transaction(action);
  }
}
