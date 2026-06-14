import 'package:flutter/foundation.dart';

import '../../../shared/enums/order_status.dart';
import '../../../shared/models/order.dart';

class BarOrdersProvider extends ChangeNotifier {
  List<Order> _orders = const [];

  List<Order> get orders => _orders;
  List<Order> byStatus(OrderStatus status) {
    return _orders.where((order) => order.status == status).toList();
  }

  void upsert(Order order) {
    final orders = [..._orders];
    final index = orders.indexWhere((entry) => entry.id == order.id);
    if (index == -1) {
      orders.add(order);
    } else {
      orders[index] = order;
    }
    orders.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    replaceAll(orders);
  }

  void updateStatus(String orderId, OrderStatus status) {
    _orders = _orders
        .map(
          (order) => order.id == orderId
              ? order.copyWith(status: status)
              : order,
        )
        .where((order) => order.status != OrderStatus.finished)
        .toList(growable: false);
    notifyListeners();
  }

  void replaceAll(List<Order> orders) {
    _orders = List.unmodifiable(orders);
    notifyListeners();
  }
}
