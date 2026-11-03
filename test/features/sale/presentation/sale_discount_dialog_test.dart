import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/features/sale/presentation/views/sale_discount_dialog.dart';

void main() {
  late int? confirmed;

  Future<void> pump(WidgetTester tester) async {
    confirmed = null;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SaleDiscountDialog(
            title: AppTexts.saleGlobalDiscount,
            base: 9000,
            current: 0,
            onConfirm: (v) => confirmed = v,
          ),
        ),
      ),
    );
  }

  testWidgets('remise en montant', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), '500');
    await tester.tap(find.text(AppTexts.confirm));

    expect(confirmed, 500);
  });

  testWidgets('remise en pourcentage : le montant est calculé et affiché', (tester) async {
    await pump(tester);
    await tester.tap(find.text(AppTexts.percent));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '10');
    await tester.pump();

    expect(find.text(AppTexts.saleDiscountPercentOf('10', Convert.numberToDisplay(900))), findsOneWidget);
    await tester.tap(find.text(AppTexts.confirm));
    expect(confirmed, 900);
  });

  testWidgets('ouverte par showSaleDiscountDialog : un clic à côté ne ferme pas, Échap ferme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showSaleDiscountDialog(
                context: context,
                title: AppTexts.saleGlobalDiscount,
                base: 9000,
                current: 0,
                onConfirm: (_) {},
              ),
              child: const Text('ouvrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
    expect(find.byType(SaleDiscountDialog), findsOneWidget);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byType(SaleDiscountDialog), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(SaleDiscountDialog), findsNothing);
  });

  testWidgets('la remise ne dépasse pas la base', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), '20000');
    await tester.tap(find.text(AppTexts.confirm));

    expect(confirmed, 9000);
  });
}
