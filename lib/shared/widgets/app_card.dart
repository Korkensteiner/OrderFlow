import 'package:flutter/material.dart';

import '../styles/card_styles.dart';

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(padding: OrderflowCardStyles.padding, child: child),
    );
  }
}
