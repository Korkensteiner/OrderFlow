import 'package:flutter/material.dart';

import '../../../shared/extensions/money_extensions.dart';
import '../../../shared/models/revenue_summary.dart';
import '../../../shared/widgets/app_card.dart';

class RevenueSummaryCard extends StatelessWidget {
  const RevenueSummaryCard({super.key, required this.summary});

  final RevenueSummary summary;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Umsatz',
            style: Theme.of(context).textTheme.titleLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Text(
            'Auftraege: ${summary.orderCount}',
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            'Brutto: ${summary.grossCents.toCurrency()}',
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            'Trinkgeld: ${summary.tipCents.toCurrency()}',
            overflow: TextOverflow.ellipsis,
          ),
          const Divider(),
          Text(
            'Gesamt: ${summary.totalCents.toCurrency()}',
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
