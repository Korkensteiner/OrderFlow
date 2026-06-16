import 'dart:convert';
import 'dart:io';

import '../../features/orders/repositories/order_repository.dart';
import '../../features/products/repositories/product_repository.dart';
import '../../features/events/repositories/event_repository.dart';
import '../../shared/constants/server_constants.dart';
import '../../shared/dto/create_order_request.dart';
import '../../shared/dto/update_status_request.dart';
import '../../shared/dto/websocket_event.dart';
import '../../shared/enums/order_status.dart';
import '../../shared/models/event.dart';
import 'api_routes.dart';
import 'websocket_server.dart';

class LocalServer {
  factory LocalServer() => instance;
  LocalServer._();

  static final LocalServer instance = LocalServer._();

  final _websockets = WebsocketServer();
  HttpServer? _server;
  ProductRepository? _productRepository;
  OrderRepository? _orderRepository;
  EventRepository? _eventRepository;
  Future<void> Function()? _onOrdersChanged;
  String? Function()? _currentEventId;
  String? _accessToken;

  bool get isRunning => _server != null;
  int get port => _server?.port ?? ServerConstants.defaultPort;

  Future<void> start({
    required ProductRepository productRepository,
    required OrderRepository orderRepository,
    required EventRepository eventRepository,
    required String accessToken,
    String? Function()? currentEventId,
    Future<void> Function()? onOrdersChanged,
    int port = ServerConstants.defaultPort,
  }) async {
    _productRepository = productRepository;
    _orderRepository = orderRepository;
    _eventRepository = eventRepository;
    _onOrdersChanged = onOrdersChanged;
    _currentEventId = currentEventId;
    _accessToken = accessToken;

    if (_server != null) {
      return;
    }

    _server = await HttpServer.bind(InternetAddress.anyIPv4, port);
    _server!.listen(_handleRequest);
  }

  Future<void> stop() async {
    await _websockets.close();
    await _server?.close(force: true);
    _server = null;
  }

  void broadcastOrderCreated(Map<String, Object?> order) {
    _websockets.broadcast(
      WebsocketEvent(type: 'order_created', payload: {'order': order}),
    );
  }

  void broadcastOrderStatusUpdated(String orderId, String status) {
    _websockets.broadcast(
      WebsocketEvent(
        type: 'order_status_updated',
        payload: {'orderId': orderId, 'status': status},
      ),
    );
  }

  Future<void> _handleRequest(HttpRequest request) async {
    try {
      _setCorsHeaders(request.response);
      if (request.method == 'OPTIONS') {
        await _sendJson(request.response, {});
        return;
      }

      if (request.uri.path == ServerConstants.websocketPath) {
        _authorize(request);
        await _websockets.add(request);
        return;
      }

      _authorize(request);

      if (request.method == 'GET' && request.uri.path == ApiRoutes.products) {
        final products = await _requireProductRepository().loadProducts();
        await _sendJson(request.response, {
          'products': products.map((product) => product.toJson()).toList(),
        });
        return;
      }

      if (request.method == 'GET' && request.uri.path == ApiRoutes.activeEvent) {
        final currentEvent = await _loadActiveEvent();
        await _sendJson(request.response, {
          'event': currentEvent?.toJson(),
        });
        return;
      }

      if (request.uri.path == ApiRoutes.orders) {
        if (request.method == 'GET') {
          await _handleGetOrders(request);
          return;
        }
        if (request.method == 'POST') {
          await _handleCreateOrder(request);
          return;
        }
      }

      final statusMatch = RegExp(
        r'^/orders/([^/]+)/status$',
      ).firstMatch(request.uri.path);
      if (statusMatch != null && request.method == 'PATCH') {
        await _handleUpdateStatus(request, statusMatch.group(1)!);
        return;
      }

      request.response.statusCode = HttpStatus.notFound;
      await _sendJson(request.response, {'error': 'Not found'});
    } on HttpException catch (error) {
      request.response.statusCode = error.message == 'Unauthorized'
          ? HttpStatus.unauthorized
          : HttpStatus.badRequest;
      await _sendJson(request.response, {'error': error.message});
    } catch (error) {
      request.response.statusCode = HttpStatus.internalServerError;
      await _sendJson(request.response, {'error': error.toString()});
    }
  }

  void _authorize(HttpRequest request) {
    final token = request.headers.value(ServerConstants.authHeader);
    final expectedToken = _accessToken;
    if (expectedToken == null || expectedToken.isEmpty) {
      throw StateError('Access token is not configured.');
    }
    if (token != expectedToken) {
      throw const HttpException('Unauthorized');
    }
  }

  Future<void> _handleGetOrders(HttpRequest request) async {
    final orders = await _requireOrderRepository().loadOrders();
    final status = request.uri.queryParameters['status'];
    final filtered = status == 'open'
        ? orders.where((order) => order.status != OrderStatus.finished)
        : orders;
    await _sendJson(request.response, {
      'orders': filtered.map((order) => order.toJson()).toList(),
    });
  }

  Future<void> _handleCreateOrder(HttpRequest request) async {
    final body = await _readJson(request);
    final createRequest = CreateOrderRequest.fromJson(body);
    final order = await _requireOrderRepository().createOrder(
      items: createRequest.items,
      paidCents: createRequest.paidCents,
      changeCents: createRequest.changeCents,
    );
    await _onOrdersChanged?.call();
    broadcastOrderCreated(order.toJson());
    request.response.statusCode = HttpStatus.created;
    await _sendJson(request.response, {'order': order.toJson()});
  }

  Future<void> _handleUpdateStatus(HttpRequest request, String orderId) async {
    final body = await _readJson(request);
    final updateRequest = UpdateStatusRequest.fromJson(orderId, body);
    await _requireOrderRepository().updateStatus(
      updateRequest.orderId,
      updateRequest.status,
    );
    await _onOrdersChanged?.call();
    broadcastOrderStatusUpdated(orderId, updateRequest.status.name);
    await _sendJson(request.response, updateRequest.toJson());
  }

  Future<Map<String, Object?>> _readJson(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    if (body.isEmpty) {
      return {};
    }
    return Map<String, Object?>.from(jsonDecode(body) as Map);
  }

  Future<void> _sendJson(
    HttpResponse response,
    Map<String, Object?> payload,
  ) async {
    response.headers.contentType = ContentType.json;
    response.write(jsonEncode(payload));
    await response.close();
  }

  void _setCorsHeaders(HttpResponse response) {
    response.headers.set('Access-Control-Allow-Origin', '*');
    response.headers.set(
      'Access-Control-Allow-Methods',
      'GET, POST, PATCH, OPTIONS',
    );
    response.headers.set(
      'Access-Control-Allow-Headers',
      'Content-Type, ${ServerConstants.authHeader}',
    );
  }

  ProductRepository _requireProductRepository() {
    final repository = _productRepository;
    if (repository == null) {
      throw StateError('ProductRepository is not initialized.');
    }
    return repository;
  }

  OrderRepository _requireOrderRepository() {
    final repository = _orderRepository;
    if (repository == null) {
      throw StateError('OrderRepository is not initialized.');
    }
    return repository;
  }

  EventRepository _requireEventRepository() {
    final repository = _eventRepository;
    if (repository == null) {
      throw StateError('EventRepository is not initialized.');
    }
    return repository;
  }

  Future<Event?> _loadActiveEvent() async {
    final eventId = _currentEventId?.call();
    if (eventId == null || eventId.isEmpty) {
      return null;
    }
    return _requireEventRepository().loadEventById(eventId);
  }
}
