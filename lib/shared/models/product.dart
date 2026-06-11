import '../enums/product_category.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.priceCents,
    required this.category,
    this.isActive = true,
  });

  final String id;
  final String name;
  final int priceCents;
  final ProductCategory category;
  final bool isActive;

  Product copyWith({
    String? id,
    String? name,
    int? priceCents,
    ProductCategory? category,
    bool? isActive,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      priceCents: priceCents ?? this.priceCents,
      category: category ?? this.category,
      isActive: isActive ?? this.isActive,
    );
  }
}
