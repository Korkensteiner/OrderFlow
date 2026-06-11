import '../features/products/repositories/product_repository.dart';
import '../shared/models/product.dart';

class SeedProductsLoader {
  const SeedProductsLoader(this.repository);

  final ProductRepository repository;

  Future<List<Product>> load() => repository.loadProducts();
}
