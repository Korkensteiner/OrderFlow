import 'package:flutter/material.dart';

import '../../../shared/enums/order_status.dart';
import '../../../shared/models/order.dart';
import '../../orders/repositories/order_repository.dart';
import '../widgets/order_status_column.dart';

class CocktailBarPage extends StatefulWidget {
  const CocktailBarPage({super.key});

  @override
  State<CocktailBarPage> createState() => _CocktailBarPageState();
}

class _CocktailBarPageState extends State<CocktailBarPage> {
  final _repository = OrderRepository();
  List<Order> _orders = const [];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    final orders = await _repository.loadOrders();
    if (mounted) {
      setState(() => _orders = orders);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                orders: _orders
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
