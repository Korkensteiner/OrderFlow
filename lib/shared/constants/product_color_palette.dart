import 'package:flutter/material.dart';

import '../enums/product_category.dart';

class ProductColorPalette {
  const ProductColorPalette._();

  static const List<int> selectableColors = [
    0xFFE57373,
    0xFFF06292,
    0xFFBA68C8,
    0xFF7986CB,
    0xFF4FC3F7,
    0xFF4DB6AC,
    0xFF81C784,
    0xFFFFD54F,
    0xFFFFB74D,
    0xFFA1887F,
  ];

  static const Map<ProductCategory, int> categoryDefaults = {
    ProductCategory.alcoholFree: 0xFF4FC3F7,
    ProductCategory.food: 0xFF81C784,
    ProductCategory.cocktail: 0xFFBA68C8,
    ProductCategory.alcoholic: 0xFFFFB74D,
    ProductCategory.special: 0xFFE57373,
  };

  static Color? fromValue(int? colorValue) {
    return colorValue == null ? null : Color(colorValue);
  }
}
