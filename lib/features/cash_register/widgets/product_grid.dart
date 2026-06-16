import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/extensions/money_extensions.dart';
import '../../../shared/models/product.dart';
import '../../settings/providers/settings_provider.dart';

class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.products,
    required this.onSelected,
    this.shrinkWrap = false,
    this.physics,
  });

  final List<Product> products;
  final ValueChanged<Product> onSelected;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return GridView.builder(
      shrinkWrap: shrinkWrap,
      physics: physics,
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 190,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.25,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        final buttonColor =
            product.buttonColor ??
            Color(settings.categoryColorValue(product.category));
        final brightness = ThemeData.estimateBrightnessForColor(buttonColor);
        final foregroundColor = brightness == Brightness.dark
            ? Colors.white
            : Colors.black;
        return FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: buttonColor,
            foregroundColor: foregroundColor,
          ),
          onPressed: () => onSelected(product),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                product.priceCents.toCurrency(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }
}
