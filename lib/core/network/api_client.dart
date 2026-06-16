import 'dart:convert';
import 'dart:io';

import '../../shared/constants/server_constants.dart';
import '../../shared/dto/create_order_request.dart';
import '../../shared/dto/update_status_request.dart';
import '../../shared/models/event.dart';
import '../../shared/models/order.dart';
import '../../shared/models/product.dart';
import '../server/api_routes.dart';

class ApiClient {
  ApiClient({
    required this.baseUrl,
    required this.accessToken,
    HttpClient? httpClient,
  }) : _httpClient = httpClient ?? HttpClient();

  final String baseUrl;
  final String accessToken;
  final HttpClient _httpClient;

  Future<List<Product>> loadProducts() async {
    final json = await _request('GET', ApiRoutes.products);
    final rawProducts = json['products'] as List;
    return rawProducts
        .map(
          (product) => Product.fromJson(
            Map<String, Object?>.from(product as Map),
          ),
        )
        .toList(growable: false);
  }

  Future<List<Order>> loadOpenOrders() async {
    final json = await _request('GET', '${ApiRoutes.orders}?status=open');
    final rawOrders = json['orders'] as List;
    return rawOrders
        .map((order) => Order.fromJson(Map<String, Object?>.from(order as Map)))
        .toList(growable: false);
  }

  Future<Event?> loadActiveEvent() async {
    final json = await _request('GET', ApiRoutes.activeEvent);
    final rawEvent = json['event'];
    if (rawEvent == null) {
      return null;
    }
    return Event.fromJson(Map<String, Object?>.from(rawEvent as Map));
  }

  Future<Order> createOrder(CreateOrderRequest createOrder) async {
    final json = await _request(
      'POST',
      ApiRoutes.orders,
      body: createOrder.toJson(),
    );
    return Order.fromJson(Map<String, Object?>.from(json['order'] as Map));
  }

  Future<void> updateOrderStatus(UpdateStatusRequest updateStatus) async {
    await _request(
      'PATCH',
      ApiRoutes.orderStatus(updateStatus.orderId),
      body: updateStatus.toJson(),
    );
  }

  void close() {
    _httpClient.close(force: true);
  }

  Future<Map<String, Object?>> _request(
    String method,
    String path, {
    Map<String, Object?>? body,
  }) async {
    final request = await _httpClient.openUrl(
      method,
      Uri.parse('$baseUrl$path'),
    );
    request.headers.contentType = ContentType.json;
    request.headers.set(ServerConstants.authHeader, accessToken);
    if (body != null) {
      request.write(jsonEncode(body));
    }

    final response = await request.close();
    final responseBody = await utf8.decoder.bind(response).join();
    final decoded = responseBody.isEmpty
        ? <String, Object?>{}
        : Map<String, Object?>.from(jsonDecode(responseBody) as Map);
    if (response.statusCode < HttpStatus.ok ||
        response.statusCode >= HttpStatus.multipleChoices) {
      throw HttpException(
        decoded['error'] as String? ?? 'HTTP ${response.statusCode}',
        uri: Uri.parse('$baseUrl$path'),
      );
    }
    return decoded;
  }
}
