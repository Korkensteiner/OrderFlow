import 'product.dart';

class OrderItem {
  const OrderItem({required this.product, this.quantity = 1});

  final Product product;
  final int quantity;

  int get totalCents => product.priceCents * quantity;

  factory OrderItem.fromJson(Map<String, Object?> json) {
    return OrderItem(
      product: Product.fromJson(
        Map<String, Object?>.from(json['product'] as Map),
      ),
      quantity: json['quantity'] as int? ?? 1,
    );
  }

  Map<String, Object?> toJson() {
    return {'product': product.toJson(), 'quantity': quantity};
  }

  OrderItem copyWith({Product? product, int? quantity}) {
    return OrderItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }
}
