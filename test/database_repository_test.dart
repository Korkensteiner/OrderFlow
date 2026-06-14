import 'package:flutter_test/flutter_test.dart';
import 'package:orderflow/core/database/database_service.dart';
import 'package:orderflow/core/database/database_tables.dart';
import 'package:orderflow/features/orders/repositories/order_repository.dart';
import 'package:orderflow/features/products/repositories/product_repository.dart';
import 'package:orderflow/features/revenue/repositories/revenue_repository.dart';
import 'package:orderflow/features/settings/repositories/settings_repository.dart';
import 'package:orderflow/shared/enums/order_status.dart';
import 'package:orderflow/shared/enums/product_category.dart';
import 'package:orderflow/shared/models/order_item.dart';
import 'package:orderflow/shared/models/product.dart';

void main() {
  late DatabaseService database;

  setUp(() {
    database = DatabaseService.inMemory();
  });

  tearDown(() async {
    await database.close();
  });

  test('creates all database tables and indexes', () async {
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
      contains('daily_number'),
    );
  });

  test('loads test products and persists product changes', () async {
    final repository = ProductRepository(database: database);

    await repository.loadTestProducts();
    final testProducts = await repository.loadProducts();
    expect(testProducts.map((product) => product.id), contains('cola'));
    expect(testProducts.map((product) => product.id), contains('spritz'));
    expect(testProducts.map((product) => product.id), contains('toast'));

    const product = Product(
      id: 'water',
      name: 'Wasser',
      priceCents: 200,
      category: ProductCategory.alcoholFree,
    );
    await repository.saveProduct(product);

    final products = await repository.loadProducts();
    final savedProduct = products.singleWhere((entry) => entry.id == 'water');
    expect(savedProduct.name, 'Wasser');
    expect(savedProduct.priceCents, 200);
    expect(savedProduct.category, ProductCategory.alcoholFree);
    expect(savedProduct.isActive, isTrue);
    expect(savedProduct.createdAt, isNotNull);
  });

  test('persists orders with items and updates their status', () async {
    final productRepository = ProductRepository(database: database);
    final orderRepository = OrderRepository(database: database);

    const product = Product(
      id: 'espresso',
      name: 'Espresso',
      priceCents: 300,
      category: ProductCategory.drink,
    );
    await productRepository.saveProduct(product);

    final createdOrder = await orderRepository.createOrder(
      items: const [OrderItem(product: product, quantity: 2)],
      paidCents: 700,
      tipCents: 100,
    );

    var orders = await orderRepository.loadOrders();
    var savedOrder = orders.singleWhere((order) => order.id == createdOrder.id);
    expect(savedOrder.id, '1');
    expect(savedOrder.dailyNumber, 1);
    expect(savedOrder.status, OrderStatus.newIn);
    expect(savedOrder.totalCents, 600);
    expect(savedOrder.paidCents, 700);
    expect(savedOrder.changeCents, 100);
    expect(savedOrder.tipCents, 100);
    expect(savedOrder.items, hasLength(1));
    expect(savedOrder.items.single.product.id, 'espresso');
    expect(savedOrder.items.single.product.name, 'Espresso');
    expect(savedOrder.items.single.quantity, 2);

    await orderRepository.updateStatus(createdOrder.id, OrderStatus.finished);

    orders = await orderRepository.loadOrders();
    savedOrder = orders.singleWhere((order) => order.id == createdOrder.id);
    expect(savedOrder.status, OrderStatus.finished);
  });

  test('uses simple order ids and resets customer numbers per day', () async {
    final productRepository = ProductRepository(database: database);
    final dates = [
      DateTime(2026, 6, 14, 10),
      DateTime(2026, 6, 14, 11),
      DateTime(2026, 6, 15, 10),
    ];
    var dateIndex = 0;
    final orderRepository = OrderRepository(
      database: database,
      now: () => dates[dateIndex++],
    );

    const product = Product(
      id: 'soda',
      name: 'Soda',
      priceCents: 250,
      category: ProductCategory.alcoholFree,
    );
    await productRepository.saveProduct(product);

    final firstOrder = await orderRepository.createOrder(
      items: const [OrderItem(product: product)],
      paidCents: 250,
    );
    final secondOrder = await orderRepository.createOrder(
      items: const [OrderItem(product: product)],
      paidCents: 250,
    );
    final nextDayOrder = await orderRepository.createOrder(
      items: const [OrderItem(product: product)],
      paidCents: 250,
    );

    expect(firstOrder.id, '1');
    expect(secondOrder.id, '2');
    expect(nextDayOrder.id, '3');
    expect(firstOrder.dailyNumber, 1);
    expect(secondOrder.dailyNumber, 2);
    expect(nextDayOrder.dailyNumber, 1);
  });

  test('summarizes persisted finished order revenue', () async {
    final productRepository = ProductRepository(database: database);
    final orderRepository = OrderRepository(database: database);
    const revenueRepository = RevenueRepository();

    const product = Product(
      id: 'spritz-test',
      name: 'Spritz',
      priceCents: 600,
      category: ProductCategory.drink,
    );
    await productRepository.saveProduct(product);

    final finishedOrder = await orderRepository.createOrder(
      items: const [OrderItem(product: product, quantity: 2)],
      paidCents: 1200,
      tipCents: 150,
    );
    await orderRepository.updateStatus(finishedOrder.id, OrderStatus.finished);
    await orderRepository.createOrder(
      items: const [OrderItem(product: product)],
      paidCents: 600,
    );

    final summary = await revenueRepository.summarize(
      await orderRepository.loadOrders(),
    );

    expect(summary.orderCount, 1);
    expect(summary.grossCents, 1200);
    expect(summary.tipCents, 150);
  });

  test('persists settings by key', () async {
    final repository = SettingsRepository(database: database);

    await repository.setValue('mode', 'host');
    await repository.setValue('port', '8080');
    await repository.setValue('mode', 'client');

    expect(await repository.getValue('mode'), 'client');
    expect(await repository.getValue('port'), '8080');
    expect(await repository.getValue('missing'), isNull);

    final settings = await repository.getAll();
    expect(settings, containsPair('mode', 'client'));
    expect(settings, containsPair('port', '8080'));
  });
}
