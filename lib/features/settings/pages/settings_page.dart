import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/enums/app_mode.dart';
import '../providers/settings_provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SettingsProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Einstellungen')),
      body: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return ListView(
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
                    settings.update(mode: mode);
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: ValueKey(settings.host),
                initialValue: settings.host,
                decoration: const InputDecoration(labelText: 'Host'),
                onFieldSubmitted: (host) {
                  settings.update(host: host);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: ValueKey(settings.accessToken),
                initialValue: settings.accessToken,
                decoration: const InputDecoration(labelText: 'Zugriffstoken'),
                onFieldSubmitted: (token) {
                  if (token.trim().isNotEmpty) {
                    settings.update(token: token.trim());
                  }
                },
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: settings.regenerateToken,
                  child: const Text('Neues Token erzeugen'),
                ),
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
                    settings.update(port: port);
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
