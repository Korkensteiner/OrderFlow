import 'product.dart';

class OrderItem {
  const OrderItem({required this.product, this.quantity = 1});

  final Product product;
  final int quantity;

  int get totalCents => product.priceCents * quantity;

  OrderItem copyWith({Product? product, int? quantity}) {
    return OrderItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }
}
