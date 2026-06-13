enum ProductCategory {
  drink('Getraenk'),
  food('Essen'),
  alcoholFree('Alkoholfrei');

  const ProductCategory(this.label);
  final String label;
}
