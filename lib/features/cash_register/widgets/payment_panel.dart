import 'package:flutter/material.dart';

import '../../../shared/extensions/money_extensions.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';

class PaymentPanel extends StatelessWidget {
  const PaymentPanel({
    super.key,
    required this.totalCents,
    required this.onCheckout,
    required this.canCheckout,
  });

  final int totalCents;
  final VoidCallback onCheckout;
  final bool canCheckout;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Zahlung',
            style: Theme.of(context).textTheme.titleLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Text(
            'Zu zahlen: ${totalCents.toCurrency()}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Auftrag abschliessen',
            onPressed: canCheckout ? onCheckout : null,
          ),
        ],
      ),
    );
  }
}
