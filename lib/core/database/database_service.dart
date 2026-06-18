import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;

import 'database_migrations.dart';

class DatabaseService {
  factory DatabaseService() => instance;

  DatabaseService._() : _databasePath = null, _useFfi = false;

  DatabaseService.inMemory()
    : _databasePath = ffi.inMemoryDatabasePath,
      _useFfi = true;

  static final DatabaseService instance = DatabaseService._();

  static const _databaseName = 'orderflow.db';
  static var _isFfiInitialized = false;

  final String? _databasePath;
  final bool _useFfi;
  sqflite.Database? _database;

  bool get isOpen => _database?.isOpen ?? false;
  sqflite.Database get database {
    final db = _database;
    if (db == null || !db.isOpen) {
      throw StateError('Database is not open. Call open() first.');
    }
    return db;
  }

  Future<sqflite.Database> open() async {
    final existing = _database;
    if (existing != null && existing.isOpen) {
      return existing;
    }

    final factory = _databaseFactory;

    final databasePath = await resolveDatabasePath();
    _database = await factory.openDatabase(
      databasePath,
      options: sqflite.OpenDatabaseOptions(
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
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            final batch = db.batch();
            for (final statement in DatabaseMigrations.version2Statements) {
              batch.execute(statement);
            }
            await batch.commit(noResult: true);
          }
          if (oldVersion < 3) {
            final batch = db.batch();
            for (final statement in DatabaseMigrations.version3Statements) {
              batch.execute(statement);
            }
            await batch.commit(noResult: true);
          }
          if (oldVersion < 4) {
            final batch = db.batch();
            for (final statement in DatabaseMigrations.version4Statements) {
              batch.execute(statement);
            }
            await batch.commit(noResult: true);
          }
        },
      ),
    );
    return _database!;
  }

  Future<String> resolveDatabasePath() async {
    final factory = _databaseFactory;
    final databasesPath = await factory.getDatabasesPath();
    return _databasePath ?? path.join(databasesPath, _databaseName);
  }

  sqflite.DatabaseFactory get _databaseFactory {
    if (!_useFfi &&
        (Platform.isAndroid || Platform.isIOS || Platform.isMacOS)) {
      return sqflite.databaseFactory;
    }

    if (!_isFfiInitialized) {
      ffi.sqfliteFfiInit();
      _isFfiInitialized = true;
    }
    return ffi.databaseFactoryFfi;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Future<T> withClosedDatabase<T>(
    Future<T> Function(String databasePath) action,
  ) async {
    final wasOpen = isOpen;
    if (wasOpen) {
      await close();
    }
    try {
      final databasePath = await resolveDatabasePath();
      return await action(databasePath);
    } finally {
      if (wasOpen) {
        await open();
      }
    }
  }

  Future<void> replaceWithFile(String sourcePath) async {
    await withClosedDatabase((databasePath) async {
      final sourceFile = File(sourcePath);
      if (!await sourceFile.exists()) {
        throw StateError('Backup file does not exist: $sourcePath');
      }
      final targetFile = File(databasePath);
      await targetFile.parent.create(recursive: true);
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      await sourceFile.copy(databasePath);
    });
  }

  Future<int> insert(String table, Map<String, Object?> values) async {
    final db = await open();
    return db.insert(
      table,
      values,
      conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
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

  Future<T> transaction<T>(
    Future<T> Function(sqflite.Transaction txn) action,
  ) async {
    final db = await open();
    return db.transaction(action);
  }
}
