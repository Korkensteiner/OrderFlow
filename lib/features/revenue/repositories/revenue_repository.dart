import '../../../shared/models/order.dart';
import '../../../shared/models/revenue_summary.dart';
import '../../../shared/enums/order_status.dart';

class RevenueRepository {
  const RevenueRepository();

  Future<RevenueSummary> summarize(List<Order> orders) async {
    final finished = orders.where(
      (order) => order.status == OrderStatus.finished,
    );
    return RevenueSummary(
      orderCount: finished.length,
      grossCents: finished.fold(0, (sum, order) => sum + order.totalCents),
      tipCents: finished.fold(0, (sum, order) => sum + order.tipCents),
    );
  }
}
