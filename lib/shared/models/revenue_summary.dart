class RevenueSummary {
  const RevenueSummary({
    required this.orderCount,
    required this.grossCents,
    required this.tipCents,
  });

  final int orderCount;
  final int grossCents;
  final int tipCents;

  int get totalCents => grossCents + tipCents;
}
