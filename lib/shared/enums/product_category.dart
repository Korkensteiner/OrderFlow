enum ProductCategory {
  alcoholFree('Alkoholfrei', 0),
  food('Essen', 1),
  cocktail('Cocktail', 2),
  alcoholic('Alkoholisch', 3),
  special('Spezial', 4);

  const ProductCategory(this.label, this.sortOrder);
  final String label;
  final int sortOrder;

  static ProductCategory fromStorage(String value) {
    switch (value) {
      case 'alcoholFree':
        return ProductCategory.alcoholFree;
      case 'food':
        return ProductCategory.food;
      case 'drink':
        return ProductCategory.cocktail;
      case 'cocktail':
        return ProductCategory.cocktail;
      case 'alcoholic':
        return ProductCategory.alcoholic;
      case 'special':
        return ProductCategory.special;
    }
    return ProductCategory.alcoholFree;
  }
}
