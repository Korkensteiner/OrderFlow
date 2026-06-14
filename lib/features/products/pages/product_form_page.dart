import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/enums/product_category.dart';
import '../../../shared/models/product.dart';
import '../../../shared/widgets/app_button.dart';
import '../providers/product_provider.dart';

class ProductFormPage extends StatefulWidget {
  const ProductFormPage({super.key, this.product});

  final Product? product;

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late ProductCategory _category;
  late bool _isActive;
  bool _isSaving = false;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.name ?? '');
    _priceController = TextEditingController(
      text: product == null ? '' : _formatPrice(product.priceCents),
    );
    _category = product?.category ?? ProductCategory.drink;
    _isActive = product?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Produkt bearbeiten' : 'Produkt erstellen'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Bitte einen Namen eingeben.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(labelText: 'Preis in EUR'),
                validator: (value) {
                  final cents = _parsePriceToCents(value);
                  if (cents == null) {
                    return 'Bitte einen gueltigen Preis eingeben.';
                  }
                  if (cents <= 0) {
                    return 'Der Preis muss groesser als 0 sein.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<ProductCategory>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Kategorie'),
                items: [
                  for (final category in ProductCategory.values)
                    DropdownMenuItem(
                      value: category,
                      child: Text(category.label),
                    ),
                ],
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }
                  setState(() {
                    _category = value;
                  });
                },
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Produkt aktiv'),
                value: _isActive,
                onChanged: (value) {
                  setState(() {
                    _isActive = value;
                  });
                },
              ),
              if (product != null) ...[
                const SizedBox(height: 8),
                Text(
                  'ID: ${product.id}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 24),
              AppButton(
                label: _isSaving ? 'Speichert...' : 'Speichern',
                onPressed: _isSaving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<ProductProvider>();
    final existing = widget.product;
    final name = _nameController.text.trim();
    final priceCents = _parsePriceToCents(_priceController.text)!;
    final id =
        existing?.id ?? _buildUniqueId(provider.adminProducts, _slugify(name));

    setState(() {
      _isSaving = true;
    });

    try {
      await provider.save(
        Product(
          id: id,
          name: name,
          priceCents: priceCents,
          category: _category,
          isActive: _isActive,
          createdAt: existing?.createdAt,
        ),
      );

      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  int? _parsePriceToCents(String? value) {
    if (value == null) {
      return null;
    }
    final normalized = value.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      return null;
    }
    final amount = double.tryParse(normalized);
    if (amount == null) {
      return null;
    }
    return (amount * 100).round();
  }

  String _formatPrice(int cents) {
    return (cents / 100).toStringAsFixed(2);
  }

  String _buildUniqueId(List<Product> products, String baseId) {
    final normalizedBase = baseId.isEmpty ? 'produkt' : baseId;
    final ids = products.map((product) => product.id).toSet();
    if (!ids.contains(normalizedBase)) {
      return normalizedBase;
    }

    var suffix = 2;
    while (ids.contains('$normalizedBase-$suffix')) {
      suffix++;
    }
    return '$normalizedBase-$suffix';
  }

  String _slugify(String value) {
    final lower = value.toLowerCase();
    final replacements = <String, String>{
      'ae': 'ae',
      'oe': 'oe',
      'ue': 'ue',
      'ä': 'ae',
      'ö': 'oe',
      'ü': 'ue',
      'ß': 'ss',
    };

    var result = lower;
    replacements.forEach((source, target) {
      result = result.replaceAll(source, target);
    });
    result = result.replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    result = result.replaceAll(RegExp(r'^-+|-+$'), '');
    return result;
  }
}
