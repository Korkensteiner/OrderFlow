import 'package:flutter_test/flutter_test.dart';
import 'package:orderflow/shared/models/cash_payment.dart';

void main() {
  test('calculates exact payment without change or tip', () {
    const payment = CashPayment(
      totalCents: 1050,
      receivedCents: 1050,
      finalPaidCents: 1050,
    );

    expect(payment.isValid, isTrue);
    expect(payment.changeCents, 0);
    expect(payment.tipCents, 0);
    expect(payment.outstandingCents, 0);
  });

  test('calculates change and tip from received amount', () {
    const payment = CashPayment(
      totalCents: 1050,
      receivedCents: 2000,
      finalPaidCents: 1500,
    );

    expect(payment.isValid, isTrue);
    expect(payment.changeCents, 500);
    expect(payment.tipCents, 450);
    expect(payment.outstandingCents, 0);
  });

  test('marks payments invalid when received amount is too low', () {
    const payment = CashPayment(
      totalCents: 1050,
      receivedCents: 1000,
      finalPaidCents: 1000,
    );

    expect(payment.isValid, isFalse);
    expect(payment.tipCents, 0);
    expect(payment.outstandingCents, 50);
  });

  test('marks payments invalid when final amount exceeds received amount', () {
    const payment = CashPayment(
      totalCents: 1050,
      receivedCents: 1500,
      finalPaidCents: 1600,
    );

    expect(payment.isValid, isFalse);
    expect(payment.tipCents, 0);
    expect(payment.changeCents, 0);
  });
}
