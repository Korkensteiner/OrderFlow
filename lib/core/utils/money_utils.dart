class MoneyUtils {
  const MoneyUtils._();

  static int euroToCents(double value) => (value * 100).round();
  static int changeCents({required int totalCents, required int paidCents}) {
    final change = paidCents - totalCents;
    return change < 0 ? 0 : change;
  }
}
