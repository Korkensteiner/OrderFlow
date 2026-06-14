import 'package:flutter/material.dart';

import '../enums/order_status.dart';
import '../styles/status_styles.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final color = StatusStyles.color(status);
    return Chip(
      label: Text(
        status.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      side: BorderSide(color: color),
      backgroundColor: color.withAlpha(30),
    );
  }
}
