import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/database/database_service.dart';
import '../../../core/services/backup_service.dart';
import '../../../shared/constants/product_color_palette.dart';
import '../../../shared/constants/routes.dart';
import '../../../shared/enums/app_mode.dart';
import '../../../shared/enums/product_category.dart';
import '../providers/settings_provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _backupService = BackupService();
  bool _isBackupBusy = false;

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
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Zurueck',
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
              return;
            }
            Navigator.pushReplacementNamed(context, Routes.roleSelection);
          },
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Einstellungen'),
      ),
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
              DropdownButtonFormField<ThemeMode>(
                initialValue: settings.themeMode,
                decoration: const InputDecoration(labelText: 'Darstellung'),
                items: const [
                  DropdownMenuItem(
                    value: ThemeMode.light,
                    child: Text('Hell'),
                  ),
                  DropdownMenuItem(
                    value: ThemeMode.dark,
                    child: Text('Dunkel'),
                  ),
                  DropdownMenuItem(
                    value: ThemeMode.system,
                    child: Text('System'),
                  ),
                ],
                onChanged: (mode) {
                  if (mode != null) {
                    settings.update(themeMode: mode);
                  }
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Backups',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        settings.hasOneDriveSession
                            ? 'OneDrive ist verbunden.'
                            : 'OneDrive ist nicht verbunden. Backups werden lokal auf dem Geraet abgelegt.',
                      ),
                      if (settings.lastBackupAt != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Letztes Backup: ${settings.lastBackupAt!.toLocal()}',
                        ),
                        if (settings.lastBackupMode != null)
                          Text('Modus: ${settings.lastBackupMode}'),
                      ],
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          FilledButton(
                            onPressed: _isBackupBusy
                                ? null
                                : () => _connectOneDrive(settings),
                            child: Text(
                              settings.hasOneDriveSession
                                  ? 'OneDrive neu verbinden'
                                  : 'Mit OneDrive verbinden',
                            ),
                          ),
                          OutlinedButton(
                            onPressed: _isBackupBusy
                                ? null
                                : () => _backupNow(settings),
                            child: const Text('Jetzt sichern'),
                          ),
                          if (settings.hasOneDriveSession)
                            TextButton(
                              onPressed: _isBackupBusy
                                  ? null
                                  : () => _disconnectOneDrive(settings),
                              child: const Text('OneDrive trennen'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Standardfarben pro Produkttyp',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              for (final category in ProductCategory.values) ...[
                Text(
                  category.label,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final colorValue in ProductColorPalette.selectableColors)
                      _ColorOptionTile(
                        colorValue: colorValue,
                        isSelected:
                            settings.categoryColorValue(category) == colorValue,
                        onTap: () {
                          settings.updateCategoryColor(category, colorValue);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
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

  Future<void> _connectOneDrive(SettingsProvider settings) async {
    await _runBackupAction(() async {
      await _backupService.connectOneDrive(settings);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('OneDrive wurde verbunden.')),
      );
    });
  }

  Future<void> _disconnectOneDrive(SettingsProvider settings) async {
    await _runBackupAction(() async {
      await _backupService.disconnectOneDrive(settings);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('OneDrive wurde getrennt.')),
      );
    });
  }

  Future<void> _backupNow(SettingsProvider settings) async {
    await _runBackupAction(() async {
      await _backupService.backupNow(
        settings: settings,
        database: DatabaseService(),
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            settings.hasOneDriveSession
                ? 'Backup wurde ausgefuehrt. Bei OneDrive-Problemen bleibt die lokale Sicherung erhalten.'
                : 'Backup wurde lokal auf dem Geraet gespeichert.',
          ),
        ),
      );
    });
  }

  Future<void> _runBackupAction(Future<void> Function() action) async {
    setState(() {
      _isBackupBusy = true;
    });
    try {
      await action();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Backup-Aktion fehlgeschlagen: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isBackupBusy = false;
        });
      }
    }
  }
}

class _ColorOptionTile extends StatelessWidget {
  const _ColorOptionTile({
    required this.colorValue,
    required this.isSelected,
    required this.onTap,
  });

  final int colorValue;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(colorValue);
    final foregroundColor = ThemeData.estimateBrightnessForColor(color) ==
            Brightness.dark
        ? Colors.white
        : Colors.black;
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? scheme.primary : scheme.outlineVariant,
            width: isSelected ? 3 : 1,
          ),
        ),
        child: isSelected ? Icon(Icons.check, color: foregroundColor) : null,
      ),
    );
  }
}
