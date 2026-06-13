import 'package:flutter/foundation.dart';

import '../../../shared/enums/order_status.dart';
import '../../../shared/models/order.dart';
import '../../../shared/models/order_item.dart';
import '../repositories/order_repository.dart';

class OrderProvider extends ChangeNotifier {
  OrderProvider({OrderRepository? repository})
    : _repository = repository ?? OrderRepository();

  final OrderRepository _repository;
  List<Order> _orders = const [];

  List<Order> get orders => _orders;
  List<Order> byStatus(OrderStatus status) {
    return _orders.where((order) => order.status == status).toList();
  }

  Future<void> load() async {
    _orders = await _repository.loadOrders();
    notifyListeners();
  }

  Future<void> create(List<OrderItem> items, int paidCents) async {
    await _repository.createOrder(items: items, paidCents: paidCents);
    await load();
  }

  Future<void> setStatus(String orderId, OrderStatus status) async {
    await _repository.updateStatus(orderId, status);
    await load();
  }
}
