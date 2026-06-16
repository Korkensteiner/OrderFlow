class ApiRoutes {
  const ApiRoutes._();

  static const products = '/products';
  static const orders = '/orders';
  static const revenue = '/revenue';
  static const activeEvent = '/events/active';

  static String orderStatus(String orderId) => '$orders/$orderId/status';
}
