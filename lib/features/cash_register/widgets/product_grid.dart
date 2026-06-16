import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/enums/product_category.dart';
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
    final groupedProducts = {
      for (final category in ProductCategory.values)
        category: products.where((product) => product.category == category).toList(
          growable: false,
        ),
    };
    final visibleCategories = groupedProducts.entries
        .where((entry) => entry.value.isNotEmpty)
        .toList(growable: false);

    return ListView.builder(
      shrinkWrap: shrinkWrap,
      physics: physics,
      itemCount: visibleCategories.length,
      itemBuilder: (context, index) {
        final entry = visibleCategories[index];
        final category = entry.key;
        final categoryProducts = entry.value;
        final categoryColor = Color(settings.categoryColorValue(category));

        return Padding(
          padding: EdgeInsets.only(bottom: index == visibleCategories.length - 1 ? 0 : 20),
          child: _ProductCategorySection(
            category: category,
            categoryColor: categoryColor,
            products: categoryProducts,
            onSelected: onSelected,
            settings: settings,
          ),
        );
      },
    );
  }
}

class _ProductCategorySection extends StatelessWidget {
  const _ProductCategorySection({
    required this.category,
    required this.categoryColor,
    required this.products,
    required this.onSelected,
    required this.settings,
  });

  final ProductCategory category;
  final Color categoryColor;
  final List<Product> products;
  final ValueChanged<Product> onSelected;
  final SettingsProvider settings;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final titleColor = ThemeData.estimateBrightnessForColor(categoryColor) ==
            Brightness.dark
        ? Colors.white
        : Colors.black;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: categoryColor,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: scheme.shadow.withAlpha(20),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            category.label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: titleColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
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
        ),
      ],
    );
  }
}
