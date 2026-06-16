import 'package:flutter_test/flutter_test.dart';
import 'package:orderflow/shared/dto/create_order_request.dart';
import 'package:orderflow/shared/dto/host_connection_payload.dart';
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
    category: ProductCategory.cocktail,
    buttonColorValue: 0xFF7986CB,
  );

  test('serializes and parses products', () {
    final parsed = Product.fromJson(product.toJson());

    expect(parsed.id, product.id);
    expect(parsed.name, product.name);
    expect(parsed.priceCents, product.priceCents);
    expect(parsed.category, product.category);
    expect(parsed.isActive, isTrue);
    expect(parsed.buttonColorValue, product.buttonColorValue);
  });

  test('maps legacy drink category payloads to cocktail', () {
    final parsed = Product.fromJson({
      'id': 'legacy-spritz',
      'name': 'Legacy Spritz',
      'priceCents': 600,
      'category': 'drink',
      'isActive': true,
    });

    expect(parsed.category, ProductCategory.cocktail);
  });

  test('serializes and parses create order requests', () {
    const request = CreateOrderRequest(
      items: [OrderItem(product: product, quantity: 2)],
      paidCents: 1200,
      changeCents: 100,
    );

    final parsed = CreateOrderRequest.fromJson(request.toJson());

    expect(parsed.paidCents, 1200);
    expect(parsed.changeCents, 100);
    expect(parsed.items.single.product.id, 'spritz');
    expect(parsed.items.single.quantity, 2);
  });

  test('serializes and parses orders', () {
    final order = Order(
      id: '1',
      eventId: 'summer-fest',
      dailyNumber: 7,
      createdAt: DateTime(2026, 6, 14, 12),
      items: const [OrderItem(product: product, quantity: 2)],
      status: OrderStatus.inWork,
      paidCents: 1300,
      changeCents: 40,
      tipCents: 100,
    );

    final parsed = Order.fromJson(order.toJson());

    expect(parsed.id, '1');
    expect(parsed.eventId, 'summer-fest');
    expect(parsed.dailyNumber, 7);
    expect(parsed.status, OrderStatus.inWork);
    expect(parsed.totalCents, 1200);
    expect(parsed.changeCents, 40);
    expect(parsed.tipCents, 100);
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

  test('serializes and parses host connection QR payloads', () {
    const payload = HostConnectionPayload(
      host: '10.0.0.75',
      port: 8080,
      token: 'secret-token',
    );

    final parsed = HostConnectionPayload.tryParse(payload.qrData);

    expect(parsed, isNotNull);
    expect(parsed!.host, '10.0.0.75');
    expect(parsed.port, 8080);
    expect(parsed.token, 'secret-token');
    expect(parsed.httpUrl, 'http://10.0.0.75:8080');
  });

  test('parses http host urls as connection payloads', () {
    final parsed = HostConnectionPayload.tryParse(
      'http://10.0.0.75:8080?token=secret-token',
    );

    expect(parsed, isNotNull);
    expect(parsed!.host, '10.0.0.75');
    expect(parsed.port, 8080);
    expect(parsed.token, 'secret-token');
  });

  test('rejects invalid host connection payloads', () {
    expect(HostConnectionPayload.tryParse('not-a-code'), isNull);
    expect(HostConnectionPayload.tryParse('orderflow://connect'), isNull);
  });
}
