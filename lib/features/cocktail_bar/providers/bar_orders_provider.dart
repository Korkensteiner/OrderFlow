import 'package:flutter/foundation.dart';

import '../../../shared/enums/order_status.dart';
import '../../../shared/models/order.dart';

class BarOrdersProvider extends ChangeNotifier {
  List<Order> _orders = const [];

  List<Order> get orders => _orders;
  List<Order> byStatus(OrderStatus status) {
    return _orders.where((order) => order.status == status).toList();
  }

  void replaceAll(List<Order> orders) {
    _orders = List.unmodifiable(orders);
    notifyListeners();
  }
}
