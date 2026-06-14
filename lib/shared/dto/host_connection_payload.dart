import '../constants/server_constants.dart';

class HostConnectionPayload {
  const HostConnectionPayload({
    required this.host,
    this.port = ServerConstants.defaultPort,
  });

  final String host;
  final int port;

  String get httpUrl => 'http://$host:$port';
  String get qrData => 'orderflow://connect?host=$host&port=$port';

  static HostConnectionPayload? tryParse(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null) {
      return null;
    }

    if (uri.scheme == 'orderflow' && uri.host == 'connect') {
      final host = uri.queryParameters['host'];
      final port = int.tryParse(
        uri.queryParameters['port'] ?? '${ServerConstants.defaultPort}',
      );
      if (host == null || host.isEmpty || port == null) {
        return null;
      }
      return HostConnectionPayload(host: host, port: port);
    }

    if (uri.scheme == 'http' || uri.scheme == 'https') {
      if (uri.host.isEmpty) {
        return null;
      }
      return HostConnectionPayload(
        host: uri.host,
        port: uri.hasPort ? uri.port : ServerConstants.defaultPort,
      );
    }

    return null;
  }
}
