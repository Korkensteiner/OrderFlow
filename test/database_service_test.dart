import 'package:flutter_test/flutter_test.dart';
import 'package:orderflow/core/database/database_service.dart';
import 'package:orderflow/core/database/database_tables.dart';

void main() {
  late DatabaseService database;

  setUp(() {
    database = DatabaseService.inMemory();
  });

  tearDown(() async {
    await database.close();
  });

  test('creates all database tables, indexes, and order columns', () async {
    final db = await database.open();

    final objects = await db.query(
      'sqlite_master',
      columns: ['name'],
      where: 'type IN (?, ?)',
      whereArgs: ['table', 'index'],
    );
    final names = objects.map((row) => row['name'] as String).toSet();

    expect(
      names,
      containsAll({
        DatabaseTables.products,
        DatabaseTables.events,
        DatabaseTables.orders,
        DatabaseTables.orderItems,
        DatabaseTables.settings,
        'idx_order_items_order_id',
        'idx_order_items_product_id',
      }),
    );

    final orderColumns = await db.rawQuery(
      'PRAGMA table_info(${DatabaseTables.orders})',
    );
    expect(
      orderColumns.map((row) => row['name'] as String),
      containsAll(['id', 'event_id', 'daily_number', 'created_at', 'status']),
    );
  });
}
