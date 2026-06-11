import '../../../shared/enums/product_category.dart';
import '../../../shared/models/product.dart';

class ProductRepository {
  final List<Product> _products = [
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

  Future<List<Product>> loadProducts() async => List.unmodifiable(_products);

  Future<void> saveProduct(Product product) async {
    final index = _products.indexWhere((entry) => entry.id == product.id);
    if (index == -1) {
      _products.add(product);
    } else {
      _products[index] = product;
    }
  }
}
