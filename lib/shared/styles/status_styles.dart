import 'package:flutter/material.dart';

import '../enums/order_status.dart';

class StatusStyles {
  const StatusStyles._();

  static Color color(OrderStatus status) {
    return switch (status) {
      OrderStatus.newIn => Colors.blue,
      OrderStatus.inWork => Colors.orange,
      OrderStatus.later => Colors.purple,
      OrderStatus.finished => Colors.green,
    };
  }
}
