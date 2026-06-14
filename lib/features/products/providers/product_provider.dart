import 'package:flutter/foundation.dart';

import '../../../shared/models/product.dart';
import '../repositories/product_repository.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider({this._repository});

  ProductRepository? _repository;
  List<Product> _products = const [];
  List<Product> _adminProducts = const [];

  List<Product> get products => _products;
  List<Product> get adminProducts => _adminProducts;
  ProductRepository get repository => _requireRepository();

  void initialize(ProductRepository repository) {
    _repository = repository;
  }

  Future<void> loadProducts() async {
    _products = await _requireRepository().loadProducts();
    notifyListeners();
  }

  Future<void> loadAdminProducts() async {
    _adminProducts = await _requireRepository().loadProducts(
      includeInactive: true,
    );
    notifyListeners();
  }

  Future<void> save(Product product) async {
    await _requireRepository().saveProduct(product);
    await _reloadAll();
  }

  Future<void> delete(String id) async {
    await _requireRepository().deleteProduct(id);
    await _reloadAll();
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
    await _reloadAll();
  }

  Future<void> _reloadAll() async {
    _products = await _requireRepository().loadProducts();
    _adminProducts = await _requireRepository().loadProducts(
      includeInactive: true,
    );
    notifyListeners();
  }
}
