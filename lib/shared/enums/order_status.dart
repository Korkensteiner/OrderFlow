enum OrderStatus {
  newIn('Neu'),
  inWork('In Arbeit'),
  later('Spaeter'),
  finished('Fertig');

  const OrderStatus(this.label);
  final String label;
}
