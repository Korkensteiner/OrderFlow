import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/constants/routes.dart';
import '../../../shared/extensions/money_extensions.dart';
import '../../../shared/models/product.dart';
import '../providers/product_provider.dart';
import 'product_form_page.dart';
import '../../settings/providers/settings_provider.dart';

class ProductAdminPage extends StatefulWidget {
  const ProductAdminPage({super.key});

  @override
  State<ProductAdminPage> createState() => _ProductAdminPageState();
}

class _ProductAdminPageState extends State<ProductAdminPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final productProvider = context.read<ProductProvider>();
      if (productProvider.adminProducts.isEmpty) {
        productProvider.loadAdminProducts();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Zurueck',
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
              return;
            }
            Navigator.pushReplacementNamed(context, Routes.roleSelection);
          },
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Produkte'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Neu'),
      ),
      body: Consumer<ProductProvider>(
        builder: (context, productProvider, _) {
          final settings = context.watch<SettingsProvider>();
          final products = productProvider.adminProducts;

          if (products.isEmpty) {
            return const Center(child: Text('Noch keine Produkte vorhanden.'));
          }

          return RefreshIndicator(
            onRefresh: productProvider.loadAdminProducts,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) {
                final product = products[index];
                return ListTile(
                  onTap: () => _openForm(product: product),
                  leading: DecoratedBox(
                    decoration: BoxDecoration(
                      color:
                          product.buttonColor ??
                          Color(settings.categoryColorValue(product.category)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const SizedBox(width: 20, height: 20),
                  ),
                  title: Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${product.category.label} • ${product.isActive ? 'Aktiv' : 'Archiviert'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 148),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Expanded(
                          child: Text(
                            product.priceCents.toCurrency(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                          ),
                        ),
                        IconButton(
                          tooltip: product.isActive ? 'Archivieren' : 'Bereits archiviert',
                          onPressed: product.isActive
                              ? () => _confirmDelete(product)
                              : null,
                          icon: const Icon(Icons.archive_outlined),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _openForm({Product? product}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductFormPage(product: product),
      ),
    );
  }

  Future<void> _confirmDelete(Product product) async {
    final shouldDelete =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Produkt archivieren'),
              content: Text(
                'Soll "${product.name}" archiviert werden? Historische Bestellungen bleiben erhalten.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Abbrechen'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Archivieren'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!shouldDelete || !mounted) {
      return;
    }

    await context.read<ProductProvider>().delete(product.id);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"${product.name}" wurde archiviert.')),
    );
  }
}
