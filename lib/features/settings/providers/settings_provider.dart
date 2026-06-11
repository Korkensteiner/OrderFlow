import 'package:flutter/foundation.dart';

import '../../../shared/constants/server_constants.dart';
import '../../../shared/enums/app_mode.dart';
import '../repositories/settings_repository.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider({SettingsRepository? repository})
    : _repository = repository ?? SettingsRepository();

  static const _modeKey = 'mode';
  static const _hostKey = 'host';
  static const _portKey = 'port';

  final SettingsRepository _repository;
  AppMode _mode = AppMode.host;
  String _host = ServerConstants.defaultHost;
  int _port = ServerConstants.defaultPort;

  AppMode get mode => _mode;
  String get host => _host;
  int get port => _port;

  Future<void> load() async {
    final settings = await _repository.getAll();
    final storedMode = settings[_modeKey];
    final storedHost = settings[_hostKey];
    final storedPort = settings[_portKey];

    if (storedMode != null) {
      _mode = AppMode.values.firstWhere(
        (mode) => mode.name == storedMode,
        orElse: () => _mode,
      );
    }
    if (storedHost != null) {
      _host = storedHost;
    }
    if (storedPort != null) {
      _port = int.tryParse(storedPort) ?? _port;
    }
    notifyListeners();
  }

  Future<void> update({AppMode? mode, String? host, int? port}) async {
    _mode = mode ?? _mode;
    _host = host ?? _host;
    _port = port ?? _port;
    await _repository.setValue(_modeKey, _mode.name);
    await _repository.setValue(_hostKey, _host);
    await _repository.setValue(_portKey, _port.toString());
    notifyListeners();
  }
}
