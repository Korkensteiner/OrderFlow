import 'package:flutter/foundation.dart';

import '../../../shared/models/product.dart';
import '../repositories/product_repository.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider({ProductRepository? repository})
    : _repository = repository;

  ProductRepository? _repository;
  List<Product> _products = const [];

  List<Product> get products => _products;
  ProductRepository get repository => _requireRepository();

  void initialize(ProductRepository repository) {
    _repository = repository;
  }

  Future<void> loadProducts() async {
    _products = await _requireRepository().loadProducts();
    notifyListeners();
  }

  Future<void> save(Product product) async {
    await _requireRepository().saveProduct(product);
    await loadProducts();
  }

  ProductRepository _requireRepository() {
    final repository = _repository;
    if (repository == null) {
      throw StateError('ProductRepository is not initialized.');
    }
    return repository;
  }

  Future<void> loadTestProducts() async {
    await _requireRepository().loadTestProducts();
    notifyListeners();
  }
}
