import 'package:flutter/foundation.dart';

class DeviceInfoService {
  const DeviceInfoService();

  String get platformLabel {
    if (kIsWeb) {
      return 'Web';
    }
    return defaultTargetPlatform.name;
  }
}
