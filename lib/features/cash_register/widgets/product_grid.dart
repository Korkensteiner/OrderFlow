import 'package:flutter/material.dart';

import '../../../shared/extensions/money_extensions.dart';
import '../../../shared/models/product.dart';

class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.products,
    required this.onSelected,
  });

  final List<Product> products;
  final ValueChanged<Product> onSelected;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 180,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.4,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        return FilledButton.tonal(
          onPressed: () => onSelected(product),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(product.name, textAlign: TextAlign.center),
              Text(product.priceCents.toCurrency()),
            ],
          ),
        );
      },
    );
  }
}
