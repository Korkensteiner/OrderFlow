import 'package:sqflite/sqflite.dart' as sqflite;

import '../../../core/database/database_service.dart';
import '../../../core/database/database_tables.dart';
import '../../../shared/enums/product_category.dart';
import '../../../shared/models/product.dart';

class ProductRepository {
  ProductRepository({DatabaseService? database})
    : _database = database ?? DatabaseService();

  final DatabaseService _database;

  static const List<Product> _testProducts = [
    Product(
      id: 'cola',
      name: 'Cola',
      priceCents: 250,
      category: ProductCategory.alcoholFree,
    ),
    Product(
      id: 'spritz',
      name: 'Spritz',
      priceCents: 600,
      category: ProductCategory.drink,
    ),
    Product(
      id: 'toast',
      name: 'Toast',
      priceCents: 450,
      category: ProductCategory.food,
    ),
  ];

  Future<List<Product>> loadProducts() async {
    final rows = await _database.query(
      DatabaseTables.products,
      orderBy: 'category ASC, name ASC',
    );
    return List.unmodifiable(rows.map(Product.fromDatabase));
  }

  Future<void> saveProduct(Product product) async {
    await _database.insert(DatabaseTables.products, product.toDatabase());
  }

  Future<void> loadTestProducts() async {
    await _database.transaction((txn) async {
      for (final product in _testProducts) {
        await txn.insert(
          DatabaseTables.products,
          product.toDatabase(),
          conflictAlgorithm: sqflite.ConflictAlgorithm.ignore,
        );
      }
    });
  }
}
