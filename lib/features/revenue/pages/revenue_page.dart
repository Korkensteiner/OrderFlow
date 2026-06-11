import 'package:flutter/material.dart';

import '../../../shared/models/revenue_summary.dart';
import '../../orders/repositories/order_repository.dart';
import '../repositories/revenue_repository.dart';
import '../widgets/revenue_filter.dart';
import '../widgets/revenue_summary_card.dart';

class RevenuePage extends StatefulWidget {
  const RevenuePage({super.key});

  @override
  State<RevenuePage> createState() => _RevenuePageState();
}

class _RevenuePageState extends State<RevenuePage> {
  final _orderRepository = OrderRepository();
  final _revenueRepository = const RevenueRepository();
  RevenueSummary _summary = const RevenueSummary(
    orderCount: 0,
    grossCents: 0,
    tipCents: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final orders = await _orderRepository.loadOrders();
    final summary = await _revenueRepository.summarize(orders);
    if (mounted) {
      setState(() => _summary = summary);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Umsatz')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const RevenueFilter(),
            const SizedBox(height: 16),
            RevenueSummaryCard(summary: _summary),
          ],
        ),
      ),
    );
  }
}
