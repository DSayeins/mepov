import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/features/sale/presentation/views/sale_payment_parts.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );

  group('plusieurs modes', () {
    late List<SalePaymentPart> parts;

    Future<void> pumpSplit(WidgetTester tester) async {
      parts = [];
      await pump(tester, SaleSplitPayment(total: 20000, onChanged: (p) => parts = p));
      await tester.pump();
    }

    testWidgets('la première ligne propose le total en espèces', (tester) async {
      await pumpSplit(tester);
      expect(parts, [(method: PaymentMethod.cash, amount: 20000)]);
    });

    testWidgets('une ligne ajoutée propose le reste, dans un autre mode', (tester) async {
      await pumpSplit(tester);
      await tester.enterText(find.byType(TextField).first, '15000');
      await tester.pump();
      expect(find.text('${AppTexts.saleSplitRemaining} : ${Convert.numberToDisplay(5000)}'), findsOneWidget);

      await tester.tap(find.text(AppTexts.saleSplitAdd));
      await tester.pump();

      expect(parts, [(method: PaymentMethod.cash, amount: 15000), (method: PaymentMethod.card, amount: 5000)]);
      expect(find.textContaining(AppTexts.saleSplitRemaining), findsNothing);
    });

    testWidgets('un excédent est signalé', (tester) async {
      await pumpSplit(tester);
      await tester.enterText(find.byType(TextField).first, '25000');
      await tester.pump();

      expect(find.text('${AppTexts.saleSplitExcess} : ${Convert.numberToDisplay(5000)}'), findsOneWidget);
    });
  });

  group('acompte', () {
    late SalePaymentPart? part;

    Future<void> pumpDown(WidgetTester tester) async {
      part = null;
      await pump(tester, SaleDownPayment(total: 50000, onChanged: (p) => part = p));
    }

    testWidgets('un montant saisi est signalé en espèces par défaut', (tester) async {
      await pumpDown(tester);
      await tester.enterText(find.byType(TextField), '10000');
      await tester.pump();

      expect(part, (method: PaymentMethod.cash, amount: 10000));
      expect(find.text(AppTexts.saleDownPaymentTooHigh), findsNothing);
    });

    testWidgets('un acompte égal au total est refusé', (tester) async {
      await pumpDown(tester);
      await tester.enterText(find.byType(TextField), '50000');
      await tester.pump();

      expect(find.text(AppTexts.saleDownPaymentTooHigh), findsOneWidget);
    });
  });
}
