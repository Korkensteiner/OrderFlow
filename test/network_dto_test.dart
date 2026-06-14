import 'package:flutter_test/flutter_test.dart';
import 'package:orderflow/shared/dto/create_order_request.dart';
import 'package:orderflow/shared/dto/update_status_request.dart';
import 'package:orderflow/shared/dto/websocket_event.dart';
import 'package:orderflow/shared/enums/order_status.dart';
import 'package:orderflow/shared/enums/product_category.dart';
import 'package:orderflow/shared/models/order.dart';
import 'package:orderflow/shared/models/order_item.dart';
import 'package:orderflow/shared/models/product.dart';

void main() {
  const product = Product(
    id: 'spritz',
    name: 'Spritz',
    priceCents: 600,
    category: ProductCategory.drink,
  );

  test('serializes and parses products', () {
    final parsed = Product.fromJson(product.toJson());

    expect(parsed.id, product.id);
    expect(parsed.name, product.name);
    expect(parsed.priceCents, product.priceCents);
    expect(parsed.category, product.category);
    expect(parsed.isActive, isTrue);
  });

  test('serializes and parses create order requests', () {
    const request = CreateOrderRequest(
      items: [OrderItem(product: product, quantity: 2)],
      paidCents: 1200,
      tipCents: 150,
    );

    final parsed = CreateOrderRequest.fromJson(request.toJson());

    expect(parsed.paidCents, 1200);
    expect(parsed.tipCents, 150);
    expect(parsed.items.single.product.id, 'spritz');
    expect(parsed.items.single.quantity, 2);
  });

  test('serializes and parses orders', () {
    final order = Order(
      id: '1',
      dailyNumber: 7,
      createdAt: DateTime(2026, 6, 14, 12),
      items: const [OrderItem(product: product, quantity: 2)],
      status: OrderStatus.inWork,
      paidCents: 1300,
      tipCents: 100,
    );

    final parsed = Order.fromJson(order.toJson());

    expect(parsed.id, '1');
    expect(parsed.dailyNumber, 7);
    expect(parsed.status, OrderStatus.inWork);
    expect(parsed.totalCents, 1200);
    expect(parsed.changeCents, 100);
    expect(parsed.items.single.product.name, 'Spritz');
  });

  test('serializes status update and websocket events', () {
    const update = UpdateStatusRequest(
      orderId: '42',
      status: OrderStatus.finished,
    );
    final parsedUpdate = UpdateStatusRequest.fromJson('42', update.toJson());

    expect(parsedUpdate.orderId, '42');
    expect(parsedUpdate.status, OrderStatus.finished);

    const event = WebsocketEvent(
      type: 'order_status_updated',
      payload: {'orderId': '42', 'status': 'finished'},
    );
    final parsedEvent = WebsocketEvent.fromJson(event.toJson());

    expect(parsedEvent.type, 'order_status_updated');
    expect(parsedEvent.payload, containsPair('orderId', '42'));
    expect(parsedEvent.payload, containsPair('status', 'finished'));
  });
}
