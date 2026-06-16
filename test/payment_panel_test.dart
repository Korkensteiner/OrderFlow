import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orderflow/features/cash_register/widgets/payment_panel.dart';
import 'package:orderflow/shared/models/cash_payment.dart';

void main() {
  testWidgets('calculates tip and submits valid payment data', (
    tester,
  ) async {
    CashPayment? submittedPayment;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PaymentPanel(
            totalCents: 1050,
            canCheckout: true,
            onCheckout: (payment) {
              submittedPayment = payment;
            },
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField).at(0), '20');
    await tester.enterText(find.byType(TextField).at(1), '15');
    await tester.pump();

    expect(find.text('5.00 EUR'), findsOneWidget);
    expect(find.text('4.50 EUR'), findsOneWidget);

    await tester.tap(find.text('Zahlung abschliessen'));
    await tester.pump();

    expect(submittedPayment, isNotNull);
    expect(submittedPayment!.receivedCents, 2000);
    expect(submittedPayment!.changeCents, 500);
    expect(submittedPayment!.finalPaidCents, 1500);
    expect(submittedPayment!.tipCents, 450);
  });

  testWidgets('disables checkout when payment is insufficient', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PaymentPanel(
            totalCents: 1050,
            canCheckout: true,
            onCheckout: (_) {},
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField).at(0), '10');
    await tester.enterText(find.byType(TextField).at(1), '10');
    await tester.pump();

    expect(find.text('Es fehlen noch 0.50 EUR.'), findsOneWidget);

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('quick amount buttons fill received and final values', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PaymentPanel(
            totalCents: 1050,
            canCheckout: true,
            onCheckout: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('10.50 EUR'), findsOneWidget);
    expect(find.text('20.00 EUR'), findsOneWidget);

    await tester.tap(find.text('20.00 EUR'));
    await tester.pump();

    await tester.tap(find.text('Gesamtes Bargeld behalten'));
    await tester.pump();

    expect(find.text('9.50 EUR'), findsOneWidget);
    expect(find.text('0.00 EUR'), findsOneWidget);

    await tester.tap(find.text('Nur Rechnungsbetrag'));
    await tester.pump();

    expect(find.text('0.00 EUR'), findsOneWidget);
    expect(find.text('9.50 EUR'), findsOneWidget);
  });

  testWidgets('shows invalid state when final amount exceeds received', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PaymentPanel(
            totalCents: 1050,
            canCheckout: true,
            onCheckout: (_) {},
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField).at(0), '10');
    await tester.enterText(find.byType(TextField).at(1), '12');
    await tester.pump();

    expect(
      find.text('Der einbehaltene Betrag ist hoeher als das erhaltene Bargeld.'),
      findsOneWidget,
    );

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });
}
