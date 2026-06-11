import 'package:flutter/material.dart';

import '../../../shared/extensions/money_extensions.dart';
import '../repositories/product_repository.dart';

class ProductAdminPage extends StatefulWidget {
  const ProductAdminPage({super.key});

  @override
  State<ProductAdminPage> createState() => _ProductAdminPageState();
}

class _ProductAdminPageState extends State<ProductAdminPage> {
  final _repository = ProductRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Produkte')),
      body: FutureBuilder(
        future: _repository.loadProducts(),
        builder: (context, snapshot) {
          final products = snapshot.data ?? const [];
          return ListView.separated(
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
          );
        },
      ),
    );
  }
}
