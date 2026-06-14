import 'package:flutter_test/flutter_test.dart';
import 'package:orderflow/core/database/database_service.dart';
import 'package:orderflow/features/settings/repositories/settings_repository.dart';

void main() {
  late DatabaseService database;
  late SettingsRepository repository;

  setUp(() {
    database = DatabaseService.inMemory();
    repository = SettingsRepository(database: database);
  });

  tearDown(() async {
    await database.close();
  });

  test('persists and reads settings by key', () async {
    await repository.setValue('mode', 'host');
    await repository.setValue('port', '8080');

    expect(await repository.getValue('mode'), 'host');
    expect(await repository.getValue('port'), '8080');
  });

  test('replaces existing setting values', () async {
    await repository.setValue('mode', 'host');
    await repository.setValue('mode', 'client');

    expect(await repository.getValue('mode'), 'client');
  });

  test('returns null for missing settings', () async {
    expect(await repository.getValue('missing'), isNull);
  });

  test('loads all settings as a map', () async {
    await repository.setValue('mode', 'client');
    await repository.setValue('port', '8080');

    final settings = await repository.getAll();

    expect(settings, containsPair('mode', 'client'));
    expect(settings, containsPair('port', '8080'));
  });

  test('replaces existing access token values', () async {
    await repository.setValue('access_token', 'one');
    await repository.setValue('access_token', 'two');

    expect(await repository.getValue('access_token'), 'two');
  });
}
