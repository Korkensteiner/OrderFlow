import '../enums/order_status.dart';

class UpdateStatusRequest {
  const UpdateStatusRequest({required this.orderId, required this.status});

  final String orderId;
  final OrderStatus status;

  factory UpdateStatusRequest.fromJson(
    String orderId,
    Map<String, Object?> json,
  ) {
    return UpdateStatusRequest(
      orderId: orderId,
      status: OrderStatus.values.byName(json['status'] as String),
    );
  }

  Map<String, Object?> toJson() {
    return {'orderId': orderId, 'status': status.name};
  }
}
