import 'package:flutter_test/flutter_test.dart';
import 'package:orderflow/features/revenue/repositories/revenue_repository.dart';
import 'package:orderflow/shared/enums/order_status.dart';
import 'package:orderflow/shared/enums/product_category.dart';
import 'package:orderflow/shared/models/order.dart';
import 'package:orderflow/shared/models/order_item.dart';
import 'package:orderflow/shared/models/product.dart';

void main() {
  const repository = RevenueRepository();
  const product = Product(
    id: 'spritz',
    name: 'Spritz',
    priceCents: 600,
    category: ProductCategory.cocktail,
  );

  test('returns an empty summary without orders', () {
    final summary = repository.summarize(const []);

    expect(summary.orderCount, 0);
    expect(summary.grossCents, 0);
    expect(summary.tipCents, 0);
    expect(summary.totalCents, 0);
  });

  test('summarizes only finished order revenue', () {
    final summary = repository.summarize([
      Order(
        id: '1',
        eventId: 'summer-fest',
        dailyNumber: 1,
        createdAt: DateTime(2026, 6, 14, 10),
        items: const [OrderItem(product: product, quantity: 2)],
        status: OrderStatus.finished,
        paidCents: 1200,
        tipCents: 150,
      ),
      Order(
        id: '2',
        eventId: 'summer-fest',
        dailyNumber: 2,
        createdAt: DateTime(2026, 6, 14, 11),
        items: const [OrderItem(product: product)],
        status: OrderStatus.newIn,
        paidCents: 600,
        tipCents: 100,
      ),
      Order(
        id: '3',
        eventId: 'summer-fest',
        dailyNumber: 3,
        createdAt: DateTime(2026, 6, 14, 12),
        items: const [OrderItem(product: product)],
        status: OrderStatus.finished,
        paidCents: 600,
      ),
    ]);

    expect(summary.orderCount, 2);
    expect(summary.grossCents, 1800);
    expect(summary.tipCents, 150);
    expect(summary.totalCents, 1950);
  });
}
