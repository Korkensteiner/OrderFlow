import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/revenue_provider.dart';
import '../widgets/revenue_filter.dart';
import '../widgets/revenue_summary_card.dart';

class RevenuePage extends StatelessWidget {
  const RevenuePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Umsatz')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const RevenueFilter(),
            const SizedBox(height: 16),
            Consumer<RevenueProvider>(
              builder: (context, revenue, _) {
                return RevenueSummaryCard(summary: revenue.summary);
              },
            ),
          ],
        ),
      ),
    );
  }
}
