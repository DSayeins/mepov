import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/features/sale/presentation/views/sale_cash_change.dart';

void main() {
  Future<void> pump(WidgetTester tester, {int total = 4500}) =>
      tester.pumpWidget(MaterialApp(home: Scaffold(body: SaleCashChange(total: total))));

  testWidgets('montant reçu supérieur au total : monnaie à rendre', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), '10000');
    await tester.pump();

    expect(find.text(AppTexts.saleChangeDue), findsOneWidget);
    expect(find.text(Convert.numberToDisplay(5500)), findsOneWidget);
  });

  testWidgets('montant reçu insuffisant : reste à payer', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), '4000');
    await tester.pump();

    expect(find.text(AppTexts.saleAmountMissing), findsOneWidget);
    expect(find.text(Convert.numberToDisplay(500)), findsOneWidget);
  });

  testWidgets('sans saisie : rien à rendre affiché', (tester) async {
    await pump(tester);

    expect(find.text(AppTexts.saleChangeDue), findsNothing);
    expect(find.text(AppTexts.saleAmountMissing), findsNothing);
  });

  testWidgets('le total change : la monnaie est recalculée', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), '10000');
    await pump(tester, total: 6000);

    expect(find.text(Convert.numberToDisplay(4000)), findsOneWidget);
  });
}
