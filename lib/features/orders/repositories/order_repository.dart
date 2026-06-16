import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_service.dart';
import '../../../core/database/database_tables.dart';
import '../../../shared/enums/order_status.dart';
import '../../../shared/enums/product_category.dart';
import '../../../shared/models/cash_payment.dart';
import '../../../shared/models/order.dart';
import '../../../shared/models/order_item.dart';
import '../../../shared/models/product.dart';

class OrderRepository {
  OrderRepository({
    DatabaseService? database,
    DateTime Function()? now,
    String? Function()? currentEventId,
  }) : _database = database ?? DatabaseService(),
       _now = now ?? DateTime.now,
       _currentEventId = currentEventId;

  final DatabaseService _database;
  final DateTime Function() _now;
  final String? Function()? _currentEventId;

  Future<List<Order>> loadOrders() async {
    final eventId = _requireCurrentEventId();
    final orderRows = await _database.query(
      DatabaseTables.orders,
      where: 'event_id = ?',
      whereArgs: [eventId],
      orderBy: 'created_at DESC',
    );
    final orders = <Order>[];
    for (final row in orderRows) {
      final items = await _loadItems(row['id'] as String);
      orders.add(
        Order(
          id: row['id'] as String,
          eventId: row['event_id'] as String,
          dailyNumber: row['daily_number'] as int,
          createdAt: DateTime.parse(row['created_at'] as String),
          items: List.unmodifiable(items),
          status: OrderStatus.values.byName(row['status'] as String),
          paidCents: row['received_money'] as int,
          changeCents: row['change_money'] as int,
          tipCents: row['tip'] as int,
        ),
      );
    }
    return List.unmodifiable(orders);
  }

  Future<Order> createOrder({
    required List<OrderItem> items,
    required int paidCents,
    int changeCents = 0,
  }) async {
    final now = _now();
    final eventId = _requireCurrentEventId();
    return _database.transaction((txn) async {
      final orderId = await _nextOrderId(txn);
      final dailyNumber = await _nextDailyNumber(txn, now, eventId);
      final totalCents = items.fold<int>(
        0,
        (sum, item) => sum + item.totalCents,
      );
      final payment = CashPayment(
        totalCents: totalCents,
        receivedCents: paidCents,
        finalPaidCents: paidCents - changeCents,
      );
      if (!payment.isValid) {
        throw ArgumentError('Invalid payment amounts.');
      }
      final order = Order(
        id: orderId,
        eventId: eventId,
        dailyNumber: dailyNumber,
        createdAt: now,
        items: List.unmodifiable(items),
        paidCents: payment.receivedCents,
        changeCents: payment.changeCents,
        tipCents: payment.tipCents,
      );
      await txn.insert(DatabaseTables.orders, _orderToDatabase(order));
      for (var index = 0; index < items.length; index++) {
        await txn.insert(
          DatabaseTables.orderItems,
          _orderItemToDatabase(order.id, index, items[index]),
        );
      }
      return order;
    });
  }

  Future<void> updateStatus(String orderId, OrderStatus status) async {
    await _database.update(
      DatabaseTables.orders,
      {'status': status.name},
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  Future<void> saveOrder(Order order) async {
    final totalCents = order.items.fold<int>(0, (sum, item) => sum + item.totalCents);
    final payment = CashPayment(
      totalCents: totalCents,
      receivedCents: order.paidCents,
      finalPaidCents: order.paidCents - order.changeCents,
    );
    if (!payment.isValid || order.items.isEmpty) {
      throw ArgumentError('Invalid order data.');
    }

    await _database.transaction((txn) async {
      await txn.update(
        DatabaseTables.orders,
        _orderToDatabase(
          order.copyWith(
            paidCents: payment.receivedCents,
            changeCents: payment.changeCents,
            tipCents: payment.tipCents,
          ),
        ),
        where: 'id = ?',
        whereArgs: [order.id],
      );

      await txn.delete(
        DatabaseTables.orderItems,
        where: 'order_id = ?',
        whereArgs: [order.id],
      );

      for (var index = 0; index < order.items.length; index++) {
        await txn.insert(
          DatabaseTables.orderItems,
          _orderItemToDatabase(order.id, index, order.items[index]),
        );
      }
    });
  }

  Future<String> _nextOrderId(Transaction txn) async {
    final rows = await txn.query(DatabaseTables.orders, columns: ['id']);
    var nextId = rows.length + 1;
    final existingIds = rows.map((row) => row['id'] as String).toSet();
    while (existingIds.contains(nextId.toString())) {
      nextId++;
    }
    return nextId.toString();
  }

  Future<int> _nextDailyNumber(
    Transaction txn,
    DateTime createdAt,
    String eventId,
  ) async {
    final dayStart = DateTime(createdAt.year, createdAt.month, createdAt.day);
    final nextDay = dayStart.add(const Duration(days: 1));
    final rows = await txn.rawQuery(
      '''
      SELECT COALESCE(MAX(daily_number), 0) + 1 AS next_number
      FROM ${DatabaseTables.orders}
      WHERE event_id = ? AND created_at >= ? AND created_at < ?
      ''',
      [eventId, dayStart.toIso8601String(), nextDay.toIso8601String()],
    );
    return rows.first['next_number'] as int;
  }

  Future<List<OrderItem>> _loadItems(String orderId) async {
    final db = await _database.open();
    final rows = await db.rawQuery(
      '''
      SELECT
        oi.product_id,
        oi.product_name,
        oi.quantity,
        oi.unit_price,
        p.category,
        p.active,
        p.button_color,
        p.created_at
      FROM ${DatabaseTables.orderItems} oi
      INNER JOIN ${DatabaseTables.products} p ON p.id = oi.product_id
      WHERE oi.order_id = ?
      ORDER BY oi.id ASC
      ''',
      [orderId],
    );
    return rows
        .map((row) {
          final product = Product(
            id: row['product_id'] as String,
            name: row['product_name'] as String,
            priceCents: row['unit_price'] as int,
            category: ProductCategory.fromStorage(row['category'] as String),
            isActive: (row['active'] as int) == 1,
            buttonColorValue: row['button_color'] as int?,
            createdAt: DateTime.parse(row['created_at'] as String),
          );
          return OrderItem(product: product, quantity: row['quantity'] as int);
        })
        .toList(growable: false);
  }

  Map<String, Object?> _orderToDatabase(Order order) {
    return {
      'id': order.id,
      'event_id': order.eventId,
      'daily_number': order.dailyNumber,
      'created_at': order.createdAt.toIso8601String(),
      'status': order.status.name,
      'total_price': order.totalCents,
      'received_money': order.paidCents,
      'change_money': order.changeCents,
      'tip': order.tipCents,
    };
  }

  Map<String, Object?> _orderItemToDatabase(
    String orderId,
    int index,
    OrderItem item,
  ) {
    return {
      'id': '${orderId}_$index',
      'order_id': orderId,
      'product_id': item.product.id,
      'product_name': item.product.name,
      'quantity': item.quantity,
      'unit_price': item.product.priceCents,
      'total_price': item.totalCents,
    };
  }

  String _requireCurrentEventId() {
    final eventId = _currentEventId?.call();
    if (eventId == null || eventId.isEmpty) {
      return 'legacy-default';
    }
    return eventId;
  }
}
