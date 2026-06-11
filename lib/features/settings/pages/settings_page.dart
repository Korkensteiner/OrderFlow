import 'package:flutter/material.dart';

import '../../../shared/constants/server_constants.dart';
import '../../../shared/enums/app_mode.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Einstellungen')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<AppMode>(
            initialValue: AppMode.host,
            decoration: const InputDecoration(labelText: 'Modus'),
            items: [
              for (final mode in AppMode.values)
                DropdownMenuItem(value: mode, child: Text(mode.label)),
            ],
            onChanged: (_) {},
          ),
          const SizedBox(height: 16),
          const TextField(decoration: InputDecoration(labelText: 'Host')),
          const SizedBox(height: 16),
          Text('Standard-Port: ${ServerConstants.defaultPort}'),
        ],
      ),
    );
  }
}
