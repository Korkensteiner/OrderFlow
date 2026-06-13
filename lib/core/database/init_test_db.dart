import 'package:orderflow/features/products/providers/product_provider.dart';
import 'package:orderflow/features/products/repositories/product_repository.dart';

import 'database_service.dart';

class InitTestDb {
  late DatabaseService database;
  late ProductRepository productRepository;
  late ProductProvider productProvider;

  void startup() {
    database = DatabaseService.inMemory();
    productRepository = ProductRepository(database: database);
    productRepository.loadTestProducts();
    productProvider = ProductProvider(repository: productRepository);
    productProvider.loadProducts();
  }
}
