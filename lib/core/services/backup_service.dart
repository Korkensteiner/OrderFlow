import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../../features/settings/providers/settings_provider.dart';
import '../database/database_service.dart';
import 'local_backup_service.dart';
import 'onedrive_backup_service.dart';

class BackupService {
  BackupService({
    LocalBackupService? localBackupService,
    OneDriveBackupService? oneDriveBackupService,
  }) : _localBackupService = localBackupService ?? const LocalBackupService(),
       _oneDriveBackupService =
           oneDriveBackupService ?? OneDriveBackupService();

  final LocalBackupService _localBackupService;
  final OneDriveBackupService _oneDriveBackupService;

  Future<void> restoreLatestAvailable({
    required SettingsProvider settings,
    required DatabaseService database,
  }) async {
    final dbPath = await database.resolveDatabasePath();
    final dbFile = File(dbPath);
    final dbModifiedAt = await dbFile.exists() ? await dbFile.lastModified() : null;
    final localBackupModifiedAt = await _localBackupService.localBackupModifiedAt();
    DateTime? remoteModifiedAt;

    if (settings.hasOneDriveSession) {
      try {
        remoteModifiedAt = await _oneDriveBackupService.remoteBackupModifiedAt(
          settings,
        );
      } catch (_) {
        remoteModifiedAt = null;
      }
    }

    final newestTime = [
      dbModifiedAt,
      localBackupModifiedAt,
      remoteModifiedAt,
    ].whereType<DateTime>().fold<DateTime?>(
      null,
      (latest, current) =>
          latest == null || current.isAfter(latest) ? current : latest,
    );

    if (newestTime == null) {
      return;
    }

    if (remoteModifiedAt != null && remoteModifiedAt == newestTime) {
      final tempDirectory = await getTemporaryDirectory();
      final tempPath = path.join(tempDirectory.path, 'orderflow-restore.db');
      await _oneDriveBackupService.downloadBackupTo(tempPath, settings);
      await database.replaceWithFile(tempPath);
      await _localBackupService.saveBackup(database);
      await settings.updateBackupState(
        lastBackupMode: 'onedrive',
        lastBackupAt: remoteModifiedAt,
      );
      return;
    }

    if (localBackupModifiedAt != null &&
        localBackupModifiedAt == newestTime &&
        (dbModifiedAt == null || localBackupModifiedAt.isAfter(dbModifiedAt))) {
      await _localBackupService.restoreBackup(database);
      await settings.updateBackupState(
        lastBackupMode: 'local',
        lastBackupAt: localBackupModifiedAt,
      );
      return;
    }
  }

  Future<void> backupNow({
    required SettingsProvider settings,
    required DatabaseService database,
  }) async {
    await _localBackupService.saveBackup(database);
    final dbPath = await database.resolveDatabasePath();
    final dbFile = File(dbPath);
    if (settings.hasOneDriveSession) {
      try {
        await _oneDriveBackupService.uploadBackup(dbFile, settings);
        await settings.updateBackupState(
          lastBackupMode: 'onedrive',
          lastBackupAt: DateTime.now(),
        );
        return;
      } catch (_) {
        // Fall back to local backup only.
      }
    }
    await settings.updateBackupState(
      lastBackupMode: 'local',
      lastBackupAt: DateTime.now(),
    );
  }

  Future<void> connectOneDrive(SettingsProvider settings) async {
    await _oneDriveBackupService.signIn(settings);
  }

  Future<void> disconnectOneDrive(SettingsProvider settings) async {
    await _oneDriveBackupService.disconnect(settings);
  }
}
