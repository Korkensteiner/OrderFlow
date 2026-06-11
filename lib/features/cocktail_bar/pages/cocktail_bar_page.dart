import 'package:flutter/material.dart';

import '../../../shared/enums/order_status.dart';
import '../../../shared/models/order.dart';
import '../../../shared/models/order_item.dart';
import '../../../shared/models/product.dart';
import '../../../shared/enums/product_category.dart';
import '../widgets/order_status_column.dart';

class CocktailBarPage extends StatelessWidget {
  const CocktailBarPage({super.key});

  List<Order> get _demoOrders {
    const product = Product(
      id: 'spritz',
      name: 'Spritz',
      priceCents: 600,
      category: ProductCategory.getraenk,
    );
    return [
      Order(
        id: '1001',
        createdAt: DateTime.now(),
        items: const [OrderItem(product: product)],
      ),
      Order(
        id: '1002',
        createdAt: DateTime.now(),
        items: const [OrderItem(product: product, quantity: 2)],
        status: OrderStatus.inArbeit,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final orders = _demoOrders;
    return Scaffold(
      appBar: AppBar(title: const Text('Bar')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final status in OrderStatus.values) ...[
              OrderStatusColumn(
                status: status,
                orders: orders
                    .where((order) => order.status == status)
                    .toList(),
              ),
              if (status != OrderStatus.values.last) const SizedBox(width: 12),
            ],
          ],
        ),
      ),
    );
  }
}
