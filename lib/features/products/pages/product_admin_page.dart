import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/extensions/money_extensions.dart';
import '../providers/product_provider.dart';

class ProductAdminPage extends StatelessWidget {
  const ProductAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Produkte')),
      body: Consumer<ProductProvider>(
        builder: (context, productProvider, _) {
          final products = productProvider.products;

          return RefreshIndicator(
            onRefresh: productProvider.loadProducts,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) {
                final product = products[index];
                return ListTile(
                  title: Text(product.name),
                  subtitle: Text(product.category.label),
                  trailing: Text(product.priceCents.toCurrency()),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
