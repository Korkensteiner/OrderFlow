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
      category: ProductCategory.cocktail,
    ),
    Product(
      id: 'toast',
      name: 'Toast',
      priceCents: 450,
      category: ProductCategory.food,
    ),
  ];

  Future<List<Product>> loadProducts({bool includeInactive = false}) async {
    final rows = await _database.query(
      DatabaseTables.products,
      where: includeInactive ? null : 'active = ?',
      whereArgs: includeInactive ? null : [1],
      orderBy: 'active DESC, name COLLATE NOCASE ASC',
    );
    final products = rows.map(Product.fromDatabase).toList(growable: false);
    final sorted = [...products]..sort((left, right) {
      final activeCompare = left.isActive == right.isActive
          ? 0
          : (left.isActive ? -1 : 1);
      if (activeCompare != 0) {
        return activeCompare;
      }
      final categoryCompare = left.category.sortOrder.compareTo(
        right.category.sortOrder,
      );
      if (categoryCompare != 0) {
        return categoryCompare;
      }
      return left.name.toLowerCase().compareTo(right.name.toLowerCase());
    });
    return List.unmodifiable(sorted);
  }

  Future<void> saveProduct(Product product) async {
    final existing = await _database.query(
      DatabaseTables.products,
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [product.id],
      limit: 1,
    );
    if (existing.isEmpty) {
      await _database.insert(DatabaseTables.products, product.toDatabase());
      return;
    }

    await _database.update(
      DatabaseTables.products,
      product.toDatabase(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<void> deleteProduct(String id) async {
    await _database.update(
      DatabaseTables.products,
      {'active': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> loadTestProducts() async {
    await _database.transaction((txn) async {
      for (final product in _testProducts) {
        final existing = await txn.query(
          DatabaseTables.products,
          columns: ['id'],
          where: 'id = ?',
          whereArgs: [product.id],
          limit: 1,
        );
        if (existing.isEmpty) {
          await txn.insert(DatabaseTables.products, product.toDatabase());
        }
      }
    });
  }
}
