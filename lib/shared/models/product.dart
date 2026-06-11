import '../enums/product_category.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.priceCents,
    required this.category,
    this.isActive = true,
    this.createdAt,
  });

  final String id;
  final String name;
  final int priceCents;
  final ProductCategory category;
  final bool isActive;
  final DateTime? createdAt;

  factory Product.fromDatabase(Map<String, Object?> row) {
    return Product(
      id: row['id'] as String,
      name: row['name'] as String,
      priceCents: row['price'] as int,
      category: ProductCategory.values.byName(row['category'] as String),
      isActive: (row['active'] as int) == 1,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  Map<String, Object?> toDatabase() {
    return {
      'id': id,
      'name': name,
      'price': priceCents,
      'category': category.name,
      'active': isActive ? 1 : 0,
      'created_at': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  Product copyWith({
    String? id,
    String? name,
    int? priceCents,
    ProductCategory? category,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      priceCents: priceCents ?? this.priceCents,
      category: category ?? this.category,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
