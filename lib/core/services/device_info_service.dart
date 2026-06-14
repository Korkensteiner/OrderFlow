import 'dart:io';

import 'package:flutter/foundation.dart';

class DeviceInfoService {
  const DeviceInfoService();

  String get platformLabel {
    if (kIsWeb) {
      return 'Web';
    }
    return defaultTargetPlatform.name;
  }

  Future<String> localIpAddress() async {
    final interfaces = await NetworkInterface.list(
      includeLinkLocal: false,
      type: InternetAddressType.IPv4,
    );
    for (final interface in interfaces) {
      for (final address in interface.addresses) {
        if (!address.isLoopback) {
          return address.address;
        }
      }
    }
    return '127.0.0.1';
  }
}
