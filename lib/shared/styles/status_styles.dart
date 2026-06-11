import 'package:flutter/material.dart';

import '../enums/order_status.dart';

class StatusStyles {
  const StatusStyles._();

  static Color color(OrderStatus status) {
    return switch (status) {
      OrderStatus.neu => Colors.blue,
      OrderStatus.inArbeit => Colors.orange,
      OrderStatus.spaeter => Colors.purple,
      OrderStatus.fertig => Colors.green,
    };
  }
}
