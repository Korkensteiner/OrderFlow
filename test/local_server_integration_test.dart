import 'package:flutter_test/flutter_test.dart';
import 'package:orderflow/core/database/database_service.dart';
import 'package:orderflow/core/network/api_client.dart';
import 'package:orderflow/core/network/websocket_client.dart';
import 'package:orderflow/core/server/local_server.dart';
import 'package:orderflow/features/events/repositories/event_repository.dart';
import 'package:orderflow/features/orders/repositories/order_repository.dart';
import 'package:orderflow/features/products/repositories/product_repository.dart';
import 'package:orderflow/shared/constants/server_constants.dart';
import 'package:orderflow/shared/dto/create_order_request.dart';
import 'package:orderflow/shared/dto/update_status_request.dart';
import 'package:orderflow/shared/enums/order_status.dart';
import 'package:orderflow/shared/enums/product_category.dart';
import 'package:orderflow/shared/models/event.dart';
import 'package:orderflow/shared/models/order_item.dart';
import 'package:orderflow/shared/models/product.dart';

void main() {
  const accessToken = 'test-token';
  late DatabaseService database;
  late EventRepository eventRepository;
  late ProductRepository productRepository;
  late OrderRepository orderRepository;
  late LocalServer server;
  late ApiClient apiClient;

  const spritz = Product(
    id: 'spritz',
    name: 'Spritz',
    priceCents: 600,
    category: ProductCategory.cocktail,
  );
  const toast = Product(
    id: 'toast',
    name: 'Toast',
    priceCents: 450,
    category: ProductCategory.food,
  );

  setUp(() async {
    database = DatabaseService.inMemory();
    eventRepository = EventRepository(database: database);
    await eventRepository.saveEvent(
      Event(
        id: 'summer-fest',
        name: 'Summer Fest',
        startDate: DateTime(2026, 6, 14),
        endDate: DateTime(2026, 6, 15, 23, 59),
      ),
    );
    productRepository = ProductRepository(database: database);
    orderRepository = OrderRepository(
      database: database,
      currentEventId: () => 'summer-fest',
    );
    await productRepository.saveProduct(spritz);
    await productRepository.saveProduct(toast);

    server = LocalServer();
    await server.stop();
    await server.start(
      eventRepository: eventRepository,
      productRepository: productRepository,
      orderRepository: orderRepository,
      accessToken: accessToken,
      currentEventId: () => 'summer-fest',
      port: 0,
    );
    apiClient = ApiClient(
      baseUrl: 'http://127.0.0.1:${server.port}',
      accessToken: accessToken,
    );
  });

  tearDown(() async {
    apiClient.close();
    await server.stop();
    await database.close();
  });

  test('serves products from the host database', () async {
    final products = await apiClient.loadProducts();

    expect(
      products.map((product) => product.id),
      containsAll(['spritz', 'toast']),
    );
  });

  test('creates orders through the host API', () async {
    final order = await apiClient.createOrder(
      const CreateOrderRequest(
        items: [OrderItem(product: spritz, quantity: 2)],
        paidCents: 1300,
        changeCents: 0,
      ),
    );

    expect(order.id, '1');
    expect(order.dailyNumber, 1);
    expect(order.totalCents, 1200);
    expect(order.tipCents, 100);

    final persistedOrders = await orderRepository.loadOrders();
    expect(persistedOrders.single.id, order.id);
  });

  test('loads only open orders through the host API', () async {
    final finishedOrder = await orderRepository.createOrder(
      items: const [OrderItem(product: spritz)],
      paidCents: 600,
    );
    await orderRepository.updateStatus(finishedOrder.id, OrderStatus.finished);
    final openOrder = await orderRepository.createOrder(
      items: const [OrderItem(product: toast)],
      paidCents: 450,
    );

    final orders = await apiClient.loadOpenOrders();

    expect(orders.map((order) => order.id), [openOrder.id]);
  });

  test('updates order status through the host API', () async {
    final order = await orderRepository.createOrder(
      items: const [OrderItem(product: spritz)],
      paidCents: 600,
    );

    await apiClient.updateOrderStatus(
      UpdateStatusRequest(orderId: order.id, status: OrderStatus.inWork),
    );

    final orders = await orderRepository.loadOrders();
    expect(orders.single.status, OrderStatus.inWork);
  });

  test('pushes created orders and status updates over websocket', () async {
    final websocketClient = WebsocketClient();
    addTearDown(websocketClient.dispose);
    await websocketClient.connect(
      'ws://127.0.0.1:${server.port}${ServerConstants.websocketPath}',
      accessToken: accessToken,
    );

    final firstEvent = websocketClient.events.first.timeout(
      const Duration(seconds: 2),
    );
    final order = await apiClient.createOrder(
      const CreateOrderRequest(
        items: [OrderItem(product: spritz)],
        paidCents: 600,
        changeCents: 0,
      ),
    );

    final createdEvent = await firstEvent;
    expect(createdEvent.type, 'order_created');
    expect(createdEvent.payload['order'], isA<Map>());

    final secondEvent = websocketClient.events.first.timeout(
      const Duration(seconds: 2),
    );
    await apiClient.updateOrderStatus(
      UpdateStatusRequest(orderId: order.id, status: OrderStatus.finished),
    );

    final statusEvent = await secondEvent;
    expect(statusEvent.type, 'order_status_updated');
    expect(statusEvent.payload, containsPair('orderId', order.id));
    expect(statusEvent.payload, containsPair('status', 'finished'));
  });

  test('rejects API requests without the correct token', () async {
    final unauthorizedClient = ApiClient(
      baseUrl: 'http://127.0.0.1:${server.port}',
      accessToken: 'wrong-token',
    );
    addTearDown(unauthorizedClient.close);

    expect(
      unauthorizedClient.loadProducts(),
      throwsA(isA<Exception>()),
    );
  });
}
