import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/server/local_server.dart';
import '../../../core/services/device_info_service.dart';
import '../../../shared/constants/routes.dart';
import '../../../shared/dto/host_connection_payload.dart';
import '../../../shared/widgets/app_card.dart';
import '../../settings/providers/settings_provider.dart';

class HostAccessPage extends StatelessWidget {
  const HostAccessPage({super.key});

  static const _deviceInfoService = DeviceInfoService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Zurueck',
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
              return;
            }
            Navigator.pushReplacementNamed(context, Routes.cashRegister);
          },
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Bar-Geraet verbinden'),
      ),
      body: SafeArea(
        child: FutureBuilder<String>(
          future: _deviceInfoService.localIpAddress(),
          builder: (context, snapshot) {
            final host = snapshot.data;
            return Consumer<SettingsProvider>(
              builder: (context, settings, _) {
                final payload = host == null
                    ? null
                    : HostConnectionPayload(
                        host: host,
                        port: LocalServer().port,
                        token: settings.accessToken,
                      );
                final address = payload?.httpUrl ?? 'Host wird ermittelt...';

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Verbindung fuer Bar-Geraete',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Das Bar-Geraet muss mit demselben Netzwerk verbunden sein. Danach kann der QR-Code gescannt oder die Adresse manuell eingegeben werden.',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Host-Adresse',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 6),
                          SelectableText(
                            address,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (payload != null)
                      AppCard(
                        child: Column(
                          children: [
                            QrImageView(
                              data: payload.qrData,
                              size: 260,
                              backgroundColor: Colors.white,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'QR-Code mit dem Bar-Geraet scannen',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    else
                      const AppCard(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 28),
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
