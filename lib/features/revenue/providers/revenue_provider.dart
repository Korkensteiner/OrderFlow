import 'package:flutter/foundation.dart';

import '../../../shared/models/order.dart';
import '../../../shared/models/revenue_summary.dart';
import '../repositories/revenue_repository.dart';

class RevenueProvider extends ChangeNotifier {
  RevenueProvider({RevenueRepository? repository})
    : _repository = repository ?? const RevenueRepository();

  static const emptySummary = RevenueSummary(
    orderCount: 0,
    grossCents: 0,
    tipCents: 0,
  );

  final RevenueRepository _repository;
  List<Order>? _orders;
  RevenueSummary _summary = emptySummary;

  RevenueSummary get summary => _summary;

  void updateOrders(List<Order> orders) {
    if (identical(_orders, orders)) {
      return;
    }

    _orders = orders;
    _summary = _repository.summarize(orders);
    notifyListeners();
  }
}
