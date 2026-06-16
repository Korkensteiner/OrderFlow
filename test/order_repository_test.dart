import 'package:flutter_test/flutter_test.dart';
import 'package:orderflow/core/database/database_service.dart';
import 'package:orderflow/features/orders/repositories/order_repository.dart';
import 'package:orderflow/features/products/repositories/product_repository.dart';
import 'package:orderflow/shared/enums/order_status.dart';
import 'package:orderflow/shared/enums/product_category.dart';
import 'package:orderflow/shared/models/order_item.dart';
import 'package:orderflow/shared/models/product.dart';

void main() {
  late DatabaseService database;
  late ProductRepository productRepository;

  const espresso = Product(
    id: 'espresso',
    name: 'Espresso',
    priceCents: 300,
    category: ProductCategory.alcoholic,
  );
  const toast = Product(
    id: 'toast',
    name: 'Toast',
    priceCents: 450,
    category: ProductCategory.food,
  );

  setUp(() async {
    database = DatabaseService.inMemory();
    productRepository = ProductRepository(database: database);
    await productRepository.saveProduct(espresso);
    await productRepository.saveProduct(toast);
  });

  tearDown(() async {
    await database.close();
  });

  test('persists orders with items and payment details', () async {
    final repository = OrderRepository(database: database);

    final createdOrder = await repository.createOrder(
      items: const [
        OrderItem(product: espresso, quantity: 2),
        OrderItem(product: toast),
      ],
      paidCents: 2000,
      changeCents: 500,
    );

    final orders = await repository.loadOrders();
    final savedOrder = orders.singleWhere(
      (order) => order.id == createdOrder.id,
    );
    expect(savedOrder.id, '1');
    expect(savedOrder.dailyNumber, 1);
    expect(savedOrder.status, OrderStatus.newIn);
    expect(savedOrder.totalCents, 1050);
    expect(savedOrder.paidCents, 2000);
    expect(savedOrder.changeCents, 500);
    expect(savedOrder.tipCents, 450);
    expect(savedOrder.items, hasLength(2));
    expect(savedOrder.items.first.product.id, 'espresso');
    expect(savedOrder.items.first.quantity, 2);
    expect(savedOrder.items.last.product.id, 'toast');
  });

  test('updates order status', () async {
    final repository = OrderRepository(database: database);
    final createdOrder = await repository.createOrder(
      items: const [OrderItem(product: espresso)],
      paidCents: 300,
    );

    await repository.updateStatus(createdOrder.id, OrderStatus.finished);

    final orders = await repository.loadOrders();
    final savedOrder = orders.singleWhere(
      (order) => order.id == createdOrder.id,
    );
    expect(savedOrder.status, OrderStatus.finished);
  });

  test('uses simple order ids and resets customer numbers per day', () async {
    final dates = [
      DateTime(2026, 6, 14, 10),
      DateTime(2026, 6, 14, 11),
      DateTime(2026, 6, 15, 10),
    ];
    var dateIndex = 0;
    final repository = OrderRepository(
      database: database,
      now: () => dates[dateIndex++],
    );

    final firstOrder = await repository.createOrder(
      items: const [OrderItem(product: espresso)],
      paidCents: 300,
    );
    final secondOrder = await repository.createOrder(
      items: const [OrderItem(product: espresso)],
      paidCents: 300,
    );
    final nextDayOrder = await repository.createOrder(
      items: const [OrderItem(product: espresso)],
      paidCents: 300,
    );

    expect(firstOrder.id, '1');
    expect(secondOrder.id, '2');
    expect(nextDayOrder.id, '3');
    expect(firstOrder.dailyNumber, 1);
    expect(secondOrder.dailyNumber, 2);
    expect(nextDayOrder.dailyNumber, 1);
  });

  test('loads newest orders first', () async {
    final dates = [
      DateTime(2026, 6, 14, 10),
      DateTime(2026, 6, 14, 12),
    ];
    var dateIndex = 0;
    final repository = OrderRepository(
      database: database,
      now: () => dates[dateIndex++],
    );

    final olderOrder = await repository.createOrder(
      items: const [OrderItem(product: espresso)],
      paidCents: 300,
    );
    final newerOrder = await repository.createOrder(
      items: const [OrderItem(product: toast)],
      paidCents: 450,
    );

    final orders = await repository.loadOrders();

    expect(orders.map((order) => order.id), [newerOrder.id, olderOrder.id]);
  });

  test('never returns negative change', () async {
    final repository = OrderRepository(database: database);

    expect(
      () => repository.createOrder(
        items: const [OrderItem(product: toast)],
        paidCents: 100,
      ),
      throwsArgumentError,
    );
  });

  test('keeps historical orders readable after a product is archived', () async {
    final repository = OrderRepository(database: database);

    final createdOrder = await repository.createOrder(
      items: const [OrderItem(product: espresso)],
      paidCents: 300,
    );

    await productRepository.deleteProduct(espresso.id);

    final activeProducts = await productRepository.loadProducts();
    final orders = await repository.loadOrders();
    final savedOrder = orders.singleWhere((order) => order.id == createdOrder.id);

    expect(activeProducts.where((product) => product.id == espresso.id), isEmpty);
    expect(savedOrder.items.single.product.id, espresso.id);
    expect(savedOrder.items.single.product.name, 'Espresso');
    expect(savedOrder.items.single.product.isActive, isFalse);
  });

  test('rejects invalid payment amounts when return exceeds received overpayment', () async {
    final repository = OrderRepository(database: database);

    expect(
      () => repository.createOrder(
        items: const [OrderItem(product: espresso)],
        paidCents: 500,
        changeCents: 300,
      ),
      throwsArgumentError,
    );
  });

  test('updates existing orders with edited items, status and payment', () async {
    final repository = OrderRepository(database: database);

    final createdOrder = await repository.createOrder(
      items: const [OrderItem(product: espresso)],
      paidCents: 500,
      changeCents: 200,
    );

    final updatedOrder = createdOrder.copyWith(
      items: const [
        OrderItem(product: espresso, quantity: 2),
        OrderItem(product: toast),
      ],
      status: OrderStatus.inWork,
      paidCents: 2000,
      changeCents: 500,
    );

    await repository.saveOrder(updatedOrder);

    final orders = await repository.loadOrders();
    final savedOrder = orders.singleWhere((order) => order.id == createdOrder.id);

    expect(savedOrder.status, OrderStatus.inWork);
    expect(savedOrder.items, hasLength(2));
    expect(savedOrder.items.first.quantity, 2);
    expect(savedOrder.totalCents, 1050);
    expect(savedOrder.paidCents, 2000);
    expect(savedOrder.changeCents, 500);
    expect(savedOrder.tipCents, 450);
  });
}
