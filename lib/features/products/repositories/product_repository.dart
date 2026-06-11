import '../../../core/database/database_service.dart';
import '../../../core/database/database_tables.dart';
import '../../../shared/enums/product_category.dart';
import '../../../shared/models/product.dart';

class ProductRepository {
  ProductRepository({DatabaseService? database})
    : _database = database ?? DatabaseService();

  final DatabaseService _database;

  static final List<Product> _seedProducts = [
    const Product(
      id: 'cola',
      name: 'Cola',
      priceCents: 250,
      category: ProductCategory.alkoholfrei,
    ),
    const Product(
      id: 'spritz',
      name: 'Spritz',
      priceCents: 600,
      category: ProductCategory.getraenk,
    ),
    const Product(
      id: 'toast',
      name: 'Toast',
      priceCents: 450,
      category: ProductCategory.essen,
    ),
  ];

  Future<List<Product>> loadProducts() async {
    await _ensureSeedProducts();
    final rows = await _database.query(
      DatabaseTables.products,
      orderBy: 'category ASC, name ASC',
    );
    return List.unmodifiable(rows.map(Product.fromDatabase));
  }

  Future<void> saveProduct(Product product) async {
    await _database.insert(DatabaseTables.products, product.toDatabase());
  }

  Future<void> _ensureSeedProducts() async {
    final rows = await _database.query(DatabaseTables.products, limit: 1);
    if (rows.isNotEmpty) {
      return;
    }

    final db = await _database.open();
    await db.transaction((txn) async {
      for (final product in _seedProducts) {
        await txn.insert(DatabaseTables.products, product.toDatabase());
      }
    });
  }
}
