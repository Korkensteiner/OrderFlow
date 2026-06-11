import 'package:flutter/material.dart';

import '../extensions/money_extensions.dart';

class PriceText extends StatelessWidget {
  const PriceText(this.cents, {super.key});

  final int cents;

  @override
  Widget build(BuildContext context) {
    return Text(
      cents.toCurrency(),
      style: Theme.of(context).textTheme.titleMedium,
    );
  }
}
