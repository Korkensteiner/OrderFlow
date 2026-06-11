enum OrderStatus {
  neu('Neu'),
  inArbeit('In Arbeit'),
  spaeter('Spaeter'),
  fertig('Fertig');

  const OrderStatus(this.label);
  final String label;
}
