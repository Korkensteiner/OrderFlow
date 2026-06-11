import 'package:flutter/material.dart';

class OrderflowButtonStyles {
  const OrderflowButtonStyles._();

  static ButtonStyle filled(BuildContext context) {
    return FilledButton.styleFrom(
      minimumSize: const Size(44, 44),
      textStyle: Theme.of(context).textTheme.labelLarge,
    );
  }
}
