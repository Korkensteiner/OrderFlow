import 'package:flutter/foundation.dart';

import '../../../shared/models/product.dart';
import '../repositories/product_repository.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider({ProductRepository? repository})
    : _repository = repository ?? ProductRepository();

  final ProductRepository _repository;
  List<Product> _products = const [];

  List<Product> get products => _products;

  Future<void> load() async {
    _products = await _repository.loadProducts();
    notifyListeners();
  }
}
