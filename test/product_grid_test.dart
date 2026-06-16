import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:orderflow/features/cash_register/widgets/product_grid.dart';
import 'package:orderflow/features/settings/providers/settings_provider.dart';
import 'package:orderflow/features/settings/repositories/settings_repository.dart';
import 'package:orderflow/core/database/database_service.dart';
import 'package:orderflow/shared/enums/product_category.dart';
import 'package:orderflow/shared/models/product.dart';

void main() {
  testWidgets('uses category default color when product has no override', (
    tester,
  ) async {
    const product = Product(
      id: 'spritz',
      name: 'Spritz',
      priceCents: 600,
      category: ProductCategory.cocktail,
    );
    final database = DatabaseService.inMemory();
    final settings = SettingsProvider(
      repository: SettingsRepository(database: database),
    );
    await settings.load();
    await settings.updateCategoryColor(ProductCategory.cocktail, 0xFF4DB6AC);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: settings,
        child: MaterialApp(
          home: Scaffold(
            body: ProductGrid(
              products: const [product],
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    final style = button.style;

    expect(
      style?.backgroundColor?.resolve({}),
      const Color(0xFF4DB6AC),
    );

    await database.close();
  });

  testWidgets('prefers product override over category default color', (
    tester,
  ) async {
    const product = Product(
      id: 'spritz',
      name: 'Spritz',
      priceCents: 600,
      category: ProductCategory.cocktail,
      buttonColorValue: 0xFFFFB74D,
    );
    final database = DatabaseService.inMemory();
    final settings = SettingsProvider(
      repository: SettingsRepository(database: database),
    );
    await settings.load();
    await settings.updateCategoryColor(ProductCategory.cocktail, 0xFF4DB6AC);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: settings,
        child: MaterialApp(
          home: Scaffold(
            body: ProductGrid(
              products: const [product],
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    final style = button.style;

    expect(
      style?.backgroundColor?.resolve({}),
      const Color(0xFFFFB74D),
    );

    await database.close();
  });
}
