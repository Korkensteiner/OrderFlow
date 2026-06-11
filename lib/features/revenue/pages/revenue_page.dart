import 'package:flutter/material.dart';

import '../../../shared/models/revenue_summary.dart';
import '../widgets/revenue_filter.dart';
import '../widgets/revenue_summary_card.dart';

class RevenuePage extends StatelessWidget {
  const RevenuePage({super.key});

  @override
  Widget build(BuildContext context) {
    const summary = RevenueSummary(orderCount: 0, grossCents: 0, tipCents: 0);
    return Scaffold(
      appBar: AppBar(title: const Text('Umsatz')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RevenueFilter(),
            SizedBox(height: 16),
            RevenueSummaryCard(summary: summary),
          ],
        ),
      ),
    );
  }
}
