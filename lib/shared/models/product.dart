import 'package:flutter/material.dart';

import '../enums/product_category.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.priceCents,
    required this.category,
    this.isActive = true,
    this.buttonColorValue,
    this.createdAt,
  });

  final String id;
  final String name;
  final int priceCents;
  final ProductCategory category;
  final bool isActive;
  final int? buttonColorValue;
  final DateTime? createdAt;

  Color? get buttonColor =>
      buttonColorValue == null ? null : Color(buttonColorValue!);

  factory Product.fromDatabase(Map<String, Object?> row) {
    return Product(
      id: row['id'] as String,
      name: row['name'] as String,
      priceCents: row['price'] as int,
      category: ProductCategory.fromStorage(row['category'] as String),
      isActive: (row['active'] as int) == 1,
      buttonColorValue: row['button_color'] as int?,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  factory Product.fromJson(Map<String, Object?> json) {
    final createdAtValue = json['createdAt'] as String?;
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      priceCents: json['priceCents'] as int,
      category: ProductCategory.fromStorage(json['category'] as String),
      isActive: json['isActive'] as bool? ?? true,
      buttonColorValue: json['buttonColorValue'] as int?,
      createdAt: createdAtValue == null ? null : DateTime.parse(createdAtValue),
    );
  }

  Map<String, Object?> toDatabase() {
    return {
      'id': id,
      'name': name,
      'price': priceCents,
      'category': category.name,
      'active': isActive ? 1 : 0,
      'button_color': buttonColorValue,
      'created_at': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'name': name,
      'priceCents': priceCents,
      'category': category.name,
      'isActive': isActive,
      'buttonColorValue': buttonColorValue,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  Product copyWith({
    String? id,
    String? name,
    int? priceCents,
    ProductCategory? category,
    bool? isActive,
    int? buttonColorValue,
    DateTime? createdAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      priceCents: priceCents ?? this.priceCents,
      category: category ?? this.category,
      isActive: isActive ?? this.isActive,
      buttonColorValue: buttonColorValue ?? this.buttonColorValue,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
