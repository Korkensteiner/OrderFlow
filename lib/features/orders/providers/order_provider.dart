import 'package:flutter/foundation.dart';

import '../../../core/server/local_server.dart';
import '../../../shared/enums/order_status.dart';
import '../../../shared/models/order.dart';
import '../../../shared/models/order_item.dart';
import '../repositories/order_repository.dart';

class OrderProvider extends ChangeNotifier {
  OrderProvider({this._repository});

  OrderRepository? _repository;
  List<Order> _orders = const [];

  List<Order> get orders => _orders;
  OrderRepository get repository => _requireRepository();
  List<Order> byStatus(OrderStatus status) {
    return _orders.where((order) => order.status == status).toList();
  }

  void initialize(OrderRepository repository) {
    _repository = repository;
  }

  Future<void> load() async {
    _orders = await _requireRepository().loadOrders();
    notifyListeners();
  }

  Future<Order> create(
    List<OrderItem> items, {
    required int paidCents,
    int changeCents = 0,
  }) async {
    final order = await _requireRepository().createOrder(
      items: items,
      paidCents: paidCents,
      changeCents: changeCents,
    );
    await load();
    LocalServer().broadcastOrderCreated(order.toJson());
    return order;
  }

  Future<void> setStatus(String orderId, OrderStatus status) async {
    await _requireRepository().updateStatus(orderId, status);
    await load();
    LocalServer().broadcastOrderStatusUpdated(orderId, status.name);
  }

  Future<void> saveOrder(Order order) async {
    await _requireRepository().saveOrder(order);
    await load();
    LocalServer().broadcastOrderCreated(order.toJson());
  }

  OrderRepository _requireRepository() {
    final repository = _repository;
    if (repository == null) {
      throw StateError('OrderRepository is not initialized.');
    }
    return repository;
  }
}
