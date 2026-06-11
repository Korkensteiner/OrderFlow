extension MoneyExtensions on int {
  String toCurrency() => '${(this / 100).toStringAsFixed(2)} EUR';
}
