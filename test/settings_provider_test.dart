import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orderflow/core/database/database_service.dart';
import 'package:orderflow/features/settings/providers/settings_provider.dart';
import 'package:orderflow/features/settings/repositories/settings_repository.dart';
import 'package:orderflow/shared/enums/app_mode.dart';
import 'package:orderflow/shared/enums/product_category.dart';

void main() {
  late DatabaseService database;
  late SettingsProvider provider;

  setUp(() {
    database = DatabaseService.inMemory();
    provider = SettingsProvider(
      repository: SettingsRepository(database: database),
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('persists and loads theme mode', () async {
    await provider.update(themeMode: ThemeMode.dark);

    final reloaded = SettingsProvider(
      repository: SettingsRepository(database: database),
    );
    await reloaded.load();

    expect(reloaded.themeMode, ThemeMode.dark);
  });

  test('persists settings update including mode and host data', () async {
    await provider.update(
      mode: AppMode.client,
      host: '10.0.0.5',
      port: 9090,
      themeMode: ThemeMode.light,
    );

    final reloaded = SettingsProvider(
      repository: SettingsRepository(database: database),
    );
    await reloaded.load();

    expect(reloaded.mode, AppMode.client);
    expect(reloaded.host, '10.0.0.5');
    expect(reloaded.port, 9090);
    expect(reloaded.themeMode, ThemeMode.light);
    expect(reloaded.accessToken, isNotEmpty);
  });

  test('persists category default colors', () async {
    await provider.updateCategoryColor(
      ProductCategory.alcoholic,
      0xFFA1887F,
    );

    final reloaded = SettingsProvider(
      repository: SettingsRepository(database: database),
    );
    await reloaded.load();

    expect(
      reloaded.categoryColorValue(ProductCategory.alcoholic),
      0xFFA1887F,
    );
  });
}
