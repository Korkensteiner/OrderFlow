import '../../shared/constants/server_constants.dart';

class ApiRoutes {
  const ApiRoutes._();

  static const products = '${ServerConstants.apiPrefix}/products';
  static const orders = '${ServerConstants.apiPrefix}/orders';
  static const revenue = '${ServerConstants.apiPrefix}/revenue';
}
