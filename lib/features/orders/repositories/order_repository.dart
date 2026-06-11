import '../../../shared/enums/order_status.dart';
import '../../../shared/models/order.dart';
import '../../../shared/models/order_item.dart';

class OrderRepository {
  final List<Order> _orders = [];

  Future<List<Order>> loadOrders() async => List.unmodifiable(_orders);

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
    _orders.add(order);
    return order;
  }

  Future<void> updateStatus(String orderId, OrderStatus status) async {
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(status: status);
    }
  }
}
