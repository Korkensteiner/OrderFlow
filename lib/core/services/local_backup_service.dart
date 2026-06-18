import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../database/database_service.dart';

class LocalBackupService {
  const LocalBackupService();

  static const _backupDirectoryName = 'backups';
  static const _backupFileName = 'orderflow-local-latest.db';

  Future<File> localBackupFile() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final backupDirectory = Directory(
      path.join(documentsDirectory.path, _backupDirectoryName),
    );
    await backupDirectory.create(recursive: true);
    return File(path.join(backupDirectory.path, _backupFileName));
  }

  Future<DateTime?> localBackupModifiedAt() async {
    final file = await localBackupFile();
    if (!await file.exists()) {
      return null;
    }
    return file.lastModified();
  }

  Future<void> saveBackup(DatabaseService database) async {
    final backupFile = await localBackupFile();
    await database.withClosedDatabase((databasePath) async {
      final sourceFile = File(databasePath);
      if (!await sourceFile.exists()) {
        return;
      }
      if (await backupFile.exists()) {
        await backupFile.delete();
      }
      await sourceFile.copy(backupFile.path);
    });
  }

  Future<void> restoreBackup(DatabaseService database) async {
    final backupFile = await localBackupFile();
    if (!await backupFile.exists()) {
      return;
    }
    await database.replaceWithFile(backupFile.path);
  }
}
