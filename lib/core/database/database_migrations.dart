import 'database_tables.dart';

class DatabaseMigrations {
  const DatabaseMigrations._();

  static const currentVersion = 4;
  static List<String> get statements => const [
    '''
    CREATE TABLE ${DatabaseTables.products} (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      price INTEGER NOT NULL,
      category TEXT NOT NULL,
      active INTEGER NOT NULL DEFAULT 1,
      button_color INTEGER,
      created_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE ${DatabaseTables.events} (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      start_date TEXT NOT NULL,
      end_date TEXT NOT NULL,
      created_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE ${DatabaseTables.orders} (
      id TEXT PRIMARY KEY,
      event_id TEXT NOT NULL,
      daily_number INTEGER NOT NULL,
      created_at TEXT NOT NULL,
      status TEXT NOT NULL,
      total_price INTEGER NOT NULL,
      received_money INTEGER NOT NULL DEFAULT 0,
      change_money INTEGER NOT NULL DEFAULT 0,
      tip INTEGER NOT NULL DEFAULT 0
    )
    ''',
    '''
    CREATE TABLE ${DatabaseTables.orderItems} (
      id TEXT PRIMARY KEY,
      order_id TEXT NOT NULL,
      product_id TEXT NOT NULL,
      product_name TEXT NOT NULL,
      quantity INTEGER NOT NULL,
      unit_price INTEGER NOT NULL,
      total_price INTEGER NOT NULL,
      FOREIGN KEY (order_id) REFERENCES ${DatabaseTables.orders} (id)
        ON DELETE CASCADE,
      FOREIGN KEY (product_id) REFERENCES ${DatabaseTables.products} (id)
        ON DELETE RESTRICT
    )
    ''',
    '''
    CREATE TABLE ${DatabaseTables.settings} (
      key TEXT PRIMARY KEY,
      value TEXT NOT NULL
    )
    ''',
    '''
    CREATE INDEX idx_order_items_order_id
    ON ${DatabaseTables.orderItems} (order_id)
    ''',
    '''
    CREATE INDEX idx_order_items_product_id
    ON ${DatabaseTables.orderItems} (product_id)
    ''',
  ];

  static List<String> get version2Statements => const [
    '''
    ALTER TABLE ${DatabaseTables.orders}
    ADD COLUMN daily_number INTEGER NOT NULL DEFAULT 0
    ''',
  ];

  static List<String> get version3Statements => const [
    '''
    ALTER TABLE ${DatabaseTables.products}
    ADD COLUMN button_color INTEGER
    ''',
  ];

  static List<String> get version4Statements => const [
    '''
    CREATE TABLE ${DatabaseTables.events} (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      start_date TEXT NOT NULL,
      end_date TEXT NOT NULL,
      created_at TEXT NOT NULL
    )
    ''',
    '''
    INSERT INTO ${DatabaseTables.events} (
      id,
      name,
      start_date,
      end_date,
      created_at
    ) VALUES (
      'legacy-default',
      'Standard Event',
      '2026-01-01T00:00:00.000',
      '2026-01-01T23:59:59.000',
      '2026-01-01T00:00:00.000'
    )
    ''',
    '''
    ALTER TABLE ${DatabaseTables.orders}
    ADD COLUMN event_id TEXT NOT NULL DEFAULT 'legacy-default'
    ''',
  ];
}
