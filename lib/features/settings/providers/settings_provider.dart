import 'package:flutter/foundation.dart';

import '../../../shared/constants/server_constants.dart';
import '../../../shared/enums/app_mode.dart';

class SettingsProvider extends ChangeNotifier {
  AppMode _mode = AppMode.host;
  String _host = ServerConstants.defaultHost;
  int _port = ServerConstants.defaultPort;

  AppMode get mode => _mode;
  String get host => _host;
  int get port => _port;

  void update({AppMode? mode, String? host, int? port}) {
    _mode = mode ?? _mode;
    _host = host ?? _host;
    _port = port ?? _port;
    notifyListeners();
  }
}
