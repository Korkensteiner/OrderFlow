class CashPayment {
  const CashPayment({
    required this.totalCents,
    required this.receivedCents,
    required this.finalPaidCents,
  });

  final int totalCents;
  final int receivedCents;
  final int finalPaidCents;

  int get changeCents {
    final change = receivedCents - finalPaidCents;
    return change < 0 ? 0 : change;
  }

  int get outstandingCents {
    final outstanding = totalCents - finalPaidCents;
    return outstanding < 0 ? 0 : outstanding;
  }

  int get tipCents {
    if (finalPaidCents > receivedCents) {
      return 0;
    }
    final tip = finalPaidCents - totalCents;
    return tip < 0 ? 0 : tip;
  }

  bool get isValid =>
      totalCents >= 0 &&
      receivedCents >= 0 &&
      finalPaidCents >= totalCents &&
      finalPaidCents <= receivedCents;
}
