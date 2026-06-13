import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/models/revenue_summary.dart';
import '../../orders/providers/order_provider.dart';
import '../repositories/revenue_repository.dart';
import '../widgets/revenue_filter.dart';
import '../widgets/revenue_summary_card.dart';

class RevenuePage extends StatelessWidget {
  const RevenuePage({super.key});

  static const _revenueRepository = RevenueRepository();

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>().orders;

    return Scaffold(
      appBar: AppBar(title: const Text('Umsatz')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const RevenueFilter(),
            const SizedBox(height: 16),
            FutureBuilder<RevenueSummary>(
              future: _revenueRepository.summarize(orders),
              builder: (context, snapshot) {
                return RevenueSummaryCard(
                  summary:
                      snapshot.data ??
                      const RevenueSummary(
                        orderCount: 0,
                        grossCents: 0,
                        tipCents: 0,
                      ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
