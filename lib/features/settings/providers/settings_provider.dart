import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../shared/constants/server_constants.dart';
import '../../../shared/constants/product_color_palette.dart';
import '../../../shared/enums/app_mode.dart';
import '../../../shared/enums/product_category.dart';
import '../repositories/settings_repository.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider({SettingsRepository? repository})
    : _repository = repository ?? SettingsRepository();

  static const _modeKey = 'mode';
  static const _hostKey = 'host';
  static const _portKey = 'port';
  static const _tokenKey = 'access_token';
  static const _themeModeKey = 'theme_mode';
  static const _categoryColorPrefix = 'category_color_';
  static const _currentEventIdKey = 'current_event_id';

  final SettingsRepository _repository;
  AppMode _mode = AppMode.host;
  String _host = ServerConstants.defaultHost;
  int _port = ServerConstants.defaultPort;
  String _accessToken = '';
  ThemeMode _themeMode = ThemeMode.system;
  String? _currentEventId;
  Map<ProductCategory, int> _categoryColorValues = Map.of(
    ProductColorPalette.categoryDefaults,
  );

  AppMode get mode => _mode;
  String get host => _host;
  int get port => _port;
  String get accessToken => _accessToken;
  ThemeMode get themeMode => _themeMode;
  String? get currentEventId => _currentEventId;
  Map<ProductCategory, int> get categoryColorValues =>
      Map.unmodifiable(_categoryColorValues);

  int categoryColorValue(ProductCategory category) {
    return _categoryColorValues[category] ??
        ProductColorPalette.categoryDefaults[category]!;
  }

  Future<void> load() async {
    final settings = await _repository.getAll();
    final storedMode = settings[_modeKey];
    final storedHost = settings[_hostKey];
    final storedPort = settings[_portKey];
    final storedToken = settings[_tokenKey];
    final storedThemeMode = settings[_themeModeKey];
    final storedCurrentEventId = settings[_currentEventIdKey];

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
    if (storedToken != null && storedToken.isNotEmpty) {
      _accessToken = storedToken;
    } else if (_accessToken.isEmpty) {
      _accessToken = _generateToken();
      await _repository.setValue(_tokenKey, _accessToken);
    }
    if (storedThemeMode != null) {
      _themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.name == storedThemeMode,
        orElse: () => _themeMode,
      );
    }
    _currentEventId = storedCurrentEventId;
    _categoryColorValues = {
      for (final category in ProductCategory.values)
        category:
            int.tryParse(settings['$_categoryColorPrefix${category.name}'] ?? '') ??
            ProductColorPalette.categoryDefaults[category]!,
    };
    notifyListeners();
  }

  Future<void> update({
    AppMode? mode,
    String? host,
    int? port,
    String? token,
    ThemeMode? themeMode,
    String? currentEventId,
  }) async {
    _mode = mode ?? _mode;
    _host = host ?? _host;
    _port = port ?? _port;
    _accessToken = token ?? _accessToken;
    _themeMode = themeMode ?? _themeMode;
    _currentEventId = currentEventId ?? _currentEventId;
    await _repository.setValue(_modeKey, _mode.name);
    await _repository.setValue(_hostKey, _host);
    await _repository.setValue(_portKey, _port.toString());
    await _repository.setValue(_tokenKey, _accessToken);
    await _repository.setValue(_themeModeKey, _themeMode.name);
    if (_currentEventId != null) {
      await _repository.setValue(_currentEventIdKey, _currentEventId!);
    }
    notifyListeners();
  }

  Future<void> updateCategoryColor(
    ProductCategory category,
    int colorValue,
  ) async {
    _categoryColorValues = {
      ..._categoryColorValues,
      category: colorValue,
    };
    await _repository.setValue(
      '$_categoryColorPrefix${category.name}',
      colorValue.toString(),
    );
    notifyListeners();
  }

  Future<void> regenerateToken() async {
    await update(token: _generateToken());
  }

  String _generateToken() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789';
    final random = Random.secure();
    return List.generate(
      24,
      (_) => chars[random.nextInt(chars.length)],
    ).join();
  }
}
