import '../constants/server_constants.dart';

class HostConnectionPayload {
  const HostConnectionPayload({
    required this.host,
    this.port = ServerConstants.defaultPort,
    required this.token,
  });

  final String host;
  final int port;
  final String token;

  String get httpUrl => 'http://$host:$port';
  String get qrData => 'orderflow://connect?host=$host&port=$port&token=$token';

  static HostConnectionPayload? tryParse(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null) {
      return null;
    }

    if (uri.scheme == 'orderflow' && uri.host == 'connect') {
      final host = uri.queryParameters['host'];
      final token = uri.queryParameters['token'];
      final port = int.tryParse(
        uri.queryParameters['port'] ?? '${ServerConstants.defaultPort}',
      );
      if (host == null || host.isEmpty || token == null || token.isEmpty || port == null) {
        return null;
      }
      return HostConnectionPayload(host: host, port: port, token: token);
    }

    if (uri.scheme == 'http' || uri.scheme == 'https') {
      if (uri.host.isEmpty) {
        return null;
      }
      final token = uri.queryParameters['token'];
      if (token == null || token.isEmpty) {
        return null;
      }
      return HostConnectionPayload(
        host: uri.host,
        port: uri.hasPort ? uri.port : ServerConstants.defaultPort,
        token: token,
      );
    }

    return null;
  }
}
