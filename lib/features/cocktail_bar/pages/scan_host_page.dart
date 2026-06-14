import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../../shared/constants/routes.dart';
import '../../../shared/dto/host_connection_payload.dart';
import '../../../shared/enums/app_mode.dart';
import '../../settings/providers/settings_provider.dart';

class ScanHostPage extends StatefulWidget {
  const ScanHostPage({super.key});

  @override
  State<ScanHostPage> createState() => _ScanHostPageState();
}

class _ScanHostPageState extends State<ScanHostPage> {
  final _controller = MobileScannerController();
  bool _isHandlingScan = false;
  String? _error;

  @override
  void dispose() {
    unawaited(_controller.dispose());
    super.dispose();
  }

  Future<void> _handleCapture(BarcodeCapture capture) async {
    if (_isHandlingScan) {
      return;
    }

    String? rawValue;
    for (final barcode in capture.barcodes) {
      if (barcode.rawValue != null) {
        rawValue = barcode.rawValue;
        break;
      }
    }
    final payload = rawValue == null
        ? null
        : HostConnectionPayload.tryParse(rawValue);

    if (payload == null) {
      setState(() {
        _error = 'QR-Code ist kein Orderflow-Verbindungscode.';
      });
      return;
    }

    _isHandlingScan = true;
    await _controller.stop();

    if (!mounted) {
      return;
    }
    await context.read<SettingsProvider>().update(
      mode: AppMode.client,
      host: payload.host,
      port: payload.port,
      token: payload.token,
    );

    if (!mounted) {
      return;
    }
    Navigator.pushReplacementNamed(context, Routes.cocktailBar);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Host QR scannen')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: MobileScanner(
                controller: _controller,
                onDetect: _handleCapture,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Scanne den QR-Code auf der Registrierkasse.',
                    textAlign: TextAlign.center,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
