import 'package:flutter_test/flutter_test.dart';
import 'package:orderflow/core/database/database_service.dart';
import 'package:orderflow/features/products/repositories/product_repository.dart';
import 'package:orderflow/shared/enums/product_category.dart';
import 'package:orderflow/shared/models/product.dart';

void main() {
  late DatabaseService database;
  late ProductRepository repository;

  setUp(() {
    database = DatabaseService.inMemory();
    repository = ProductRepository(database: database);
  });

  tearDown(() async {
    await database.close();
  });

  test('loads seeded test products', () async {
    await repository.loadTestProducts();

    final products = await repository.loadProducts();

    expect(
      products.map((product) => product.id),
      containsAll(['cola', 'spritz', 'toast']),
    );
  });

  test('persists products with defaults and created timestamp', () async {
    const product = Product(
      id: 'water',
      name: 'Wasser',
      priceCents: 200,
      category: ProductCategory.alcoholFree,
      buttonColorValue: 0xFF4DB6AC,
    );

    await repository.saveProduct(product);

    final products = await repository.loadProducts();
    final savedProduct = products.singleWhere((entry) => entry.id == 'water');
    expect(savedProduct.name, 'Wasser');
    expect(savedProduct.priceCents, 200);
    expect(savedProduct.category, ProductCategory.alcoholFree);
    expect(savedProduct.isActive, isTrue);
    expect(savedProduct.buttonColorValue, 0xFF4DB6AC);
    expect(savedProduct.createdAt, isNotNull);
  });

  test('replaces products with the same id', () async {
    const original = Product(
      id: 'spritz',
      name: 'Spritz',
      priceCents: 600,
      category: ProductCategory.cocktail,
    );
    const updated = Product(
      id: 'spritz',
      name: 'Aperol Spritz',
      priceCents: 650,
      category: ProductCategory.cocktail,
      isActive: false,
      buttonColorValue: 0xFFFFB74D,
    );

    await repository.saveProduct(original);
    await repository.saveProduct(updated);

    final products = await repository.loadProducts(includeInactive: true);
    final savedProduct = products.singleWhere((entry) => entry.id == 'spritz');
    expect(savedProduct.name, 'Aperol Spritz');
    expect(savedProduct.priceCents, 650);
    expect(savedProduct.isActive, isFalse);
    expect(savedProduct.buttonColorValue, 0xFFFFB74D);
  });

  test('does not replace existing products when loading seed data', () async {
    const customCola = Product(
      id: 'cola',
      name: 'Cola Gross',
      priceCents: 400,
      category: ProductCategory.alcoholFree,
    );

    await repository.saveProduct(customCola);
    await repository.loadTestProducts();

    final products = await repository.loadProducts();
    final savedProduct = products.singleWhere((entry) => entry.id == 'cola');
    expect(savedProduct.name, 'Cola Gross');
    expect(savedProduct.priceCents, 400);
  });

  test('loads products sorted by category and name', () async {
    await repository.saveProduct(
      const Product(
        id: 'toast',
        name: 'Toast',
        priceCents: 450,
        category: ProductCategory.food,
      ),
    );
    await repository.saveProduct(
      const Product(
        id: 'beer',
        name: 'Bier',
        priceCents: 450,
        category: ProductCategory.alcoholic,
      ),
    );
    await repository.saveProduct(
      const Product(
        id: 'spritz',
        name: 'Spritz',
        priceCents: 600,
        category: ProductCategory.cocktail,
      ),
    );
    await repository.saveProduct(
      const Product(
        id: 'cola',
        name: 'Cola',
        priceCents: 250,
        category: ProductCategory.alcoholFree,
      ),
    );
    await repository.saveProduct(
      const Product(
        id: 'apple-juice',
        name: 'Apfelsaft',
        priceCents: 300,
        category: ProductCategory.alcoholFree,
      ),
    );

    final products = await repository.loadProducts();

    expect(products.map((product) => product.id), [
      'apple-juice',
      'cola',
      'toast',
      'spritz',
      'beer',
    ]);
  });

  test('archives products by id and excludes them from active results', () async {
    await repository.saveProduct(
      const Product(
        id: 'water',
        name: 'Wasser',
        priceCents: 200,
        category: ProductCategory.alcoholFree,
      ),
    );

    await repository.deleteProduct('water');

    final products = await repository.loadProducts();
    final adminProducts = await repository.loadProducts(includeInactive: true);

    expect(products.where((product) => product.id == 'water'), isEmpty);
    expect(adminProducts.singleWhere((product) => product.id == 'water').isActive, isFalse);
  });
}
