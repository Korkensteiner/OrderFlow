import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/enums/app_mode.dart';
import '../providers/settings_provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Einstellungen')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<AppMode>(
            initialValue: settings.mode,
            decoration: const InputDecoration(labelText: 'Modus'),
            items: [
              for (final mode in AppMode.values)
                DropdownMenuItem(value: mode, child: Text(mode.label)),
            ],
            onChanged: (mode) {
              if (mode != null) {
                context.read<SettingsProvider>().update(mode: mode);
              }
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: ValueKey(settings.host),
            initialValue: settings.host,
            decoration: const InputDecoration(labelText: 'Host'),
            onFieldSubmitted: (host) {
              context.read<SettingsProvider>().update(host: host);
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: ValueKey(settings.port),
            initialValue: settings.port.toString(),
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Port'),
            onFieldSubmitted: (value) {
              final port = int.tryParse(value);
              if (port != null) {
                context.read<SettingsProvider>().update(port: port);
              }
            },
          ),
        ],
      ),
    );
  }
}
