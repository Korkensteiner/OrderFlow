import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/constants/routes.dart';
import '../../../shared/enums/order_status.dart';
import '../../orders/providers/order_provider.dart';
import '../widgets/order_status_column.dart';

class CocktailBarPage extends StatelessWidget {
  const CocktailBarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Zurueck',
          onPressed: () {
            Navigator.pushReplacementNamed(context, Routes.roleSelection);
          },
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Bar'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Consumer<OrderProvider>(
          builder: (context, orders, _) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final status in OrderStatus.values) ...[
                  OrderStatusColumn(
                    status: status,
                    orders: orders.byStatus(status),
                  ),
                  if (status != OrderStatus.values.last)
                    const SizedBox(width: 12),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
