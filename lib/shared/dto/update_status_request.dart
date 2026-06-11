import '../enums/order_status.dart';

class UpdateStatusRequest {
  const UpdateStatusRequest({required this.orderId, required this.status});

  final String orderId;
  final OrderStatus status;
}
