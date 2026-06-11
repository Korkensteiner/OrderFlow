import '../../../core/database/database_service.dart';
import '../../../core/database/database_tables.dart';
import '../../../shared/enums/order_status.dart';
import '../../../shared/enums/product_category.dart';
import '../../../shared/models/order.dart';
import '../../../shared/models/order_item.dart';
import '../../../shared/models/product.dart';

class OrderRepository {
  OrderRepository({DatabaseService? database})
    : _database = database ?? DatabaseService();

  final DatabaseService _database;

  Future<List<Order>> loadOrders() async {
    final orderRows = await _database.query(
      DatabaseTables.orders,
      orderBy: 'created_at DESC',
    );
    final orders = <Order>[];
    for (final row in orderRows) {
      final items = await _loadItems(row['id'] as String);
      orders.add(
        Order(
          id: row['id'] as String,
          createdAt: DateTime.parse(row['created_at'] as String),
          items: List.unmodifiable(items),
          status: OrderStatus.values.byName(row['status'] as String),
          paidCents: row['received_money'] as int,
          tipCents: row['tip'] as int,
        ),
      );
    }
    return List.unmodifiable(orders);
  }

  Future<Order> createOrder({
    required List<OrderItem> items,
    required int paidCents,
    int tipCents = 0,
  }) async {
    final order = Order(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      items: List.unmodifiable(items),
      paidCents: paidCents,
      tipCents: tipCents,
    );
    await _database.transaction((txn) async {
      await txn.insert(DatabaseTables.orders, _orderToDatabase(order));
      for (var index = 0; index < items.length; index++) {
        await txn.insert(
          DatabaseTables.orderItems,
          _orderItemToDatabase(order.id, index, items[index]),
        );
      }
    });
    return order;
  }

  Future<void> updateStatus(String orderId, OrderStatus status) async {
    await _database.update(
      DatabaseTables.orders,
      {'status': status.name},
      where: 'id = ?',
      whereArgs: [orderId],
    );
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
            category: ProductCategory.values.byName(row['category'] as String),
            isActive: (row['active'] as int) == 1,
            createdAt: DateTime.parse(row['created_at'] as String),
          );
          return OrderItem(product: product, quantity: row['quantity'] as int);
        })
        .toList(growable: false);
  }

  Map<String, Object?> _orderToDatabase(Order order) {
    return {
      'id': order.id,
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
}
