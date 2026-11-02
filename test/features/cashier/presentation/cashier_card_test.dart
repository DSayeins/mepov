import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_card.dart';

CashierClosure _closure({required int gap}) => CashierClosure(
  id: 'z13',
  number: 13,
  shopId: 's1',
  shopName: 'Boutique',
  periodStart: DateTime(2026, 10, 30, 8),
  periodEnd: DateTime(2026, 10, 31, 20, 15),
  paymentsByMethod: const {},
  expense: 0,
  refund: 0,
  cashExpense: 0,
  cashRefund: 0,
  salesCount: 0,
  expensesCount: 0,
  expected: 0,
  counted: gap,
  gap: gap,
  userId: '1',
  userName: 'Awa',
  createdAt: DateTime(2026, 10, 31, 20, 15),
);

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

  Future<void> pumpCard(WidgetTester tester, Widget card, {double width = 1094}) async {
    tester.view.physicalSize = const Size(1366, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: width, child: card),
          ),
        ),
      ),
    );
  }

  final start = DateTime(2026, 10, 30, 8);
  final entry = CashierEntry(id: start.toIso8601String(), createdAt: start);

  for (final width in [1094.0, 618.0]) {
    testWidgets('caisse en cours à $width px : « Caisse en cours depuis … » et badge « Ouverte »', (tester) async {
      await pumpCard(
        tester,
        CashierCard(entry: entry, isCurrent: true, selected: false, onTap: () {}),
        width: width,
      );

      expect(find.text(AppTexts.closureSince(Convert.dateTimeToDisplay(start))), findsOneWidget);
      expect(find.text(AppTexts.cashierHistoryOpen), findsOneWidget);
    });

    testWidgets('caisse clôturée juste à $width px : « Z n°13 », période et badge « Juste »', (tester) async {
      final closure = _closure(gap: 0);
      await pumpCard(
        tester,
        CashierCard(entry: entry, closure: closure, selected: false, onTap: () {}),
        width: width,
      );

      expect(find.text(AppTexts.ticketZName(13)), findsOneWidget);
      expect(
        find.text(
          AppTexts.cashierHistoryPeriod(
            Convert.dateTimeToDisplay(closure.periodStart),
            Convert.dateTimeToDisplay(closure.periodEnd),
          ),
        ),
        findsOneWidget,
      );
      expect(find.text(AppTexts.cashierHistoryJust), findsOneWidget);
    });
  }

  testWidgets('caisse clôturée avec écart : badge « Écart » signé', (tester) async {
    await pumpCard(tester, CashierCard(entry: entry, closure: _closure(gap: -1500), selected: false, onTap: () {}));

    expect(find.text(AppTexts.cashierHistoryGap(Convert.signedNumberToDisplay(-1500))), findsOneWidget);
    expect(find.text(AppTexts.cashierHistoryJust), findsNothing);
  });

  testWidgets('Tab puis Entrée sélectionne la journée', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CashierCard(
            entry: CashierEntry(id: '2026-10-01', createdAt: DateTime(2026, 10, 1)),
            selected: false,
            onTap: () => taps++,
          ),
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(taps, 1);
  });

  // Largeur de la carte à 1366 px : 1094 px sans le panneau de détail, 618 px avec.
  for (final width in [1094.0, 618.0]) {
    testWidgets('pas de débordement à $width px, date entière sur une ligne', (tester) async {
      tester.view.physicalSize = const Size(1366, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: CashierCard(
                  entry: CashierEntry(id: '2026-09-30', createdAt: DateTime(2026, 9, 30)),
                  selected: false,
                  onTap: () {},
                ),
              ),
            ),
          ),
        ),
      );

      final date = find.text('Mercredi 30 septembre 2026');
      expect(date, findsOneWidget);
      // Une seule ligne : la hauteur du texte ne dépasse pas une ligne de bodyMedium.
      expect(tester.getSize(date).height, lessThan(30));
    });
  }
}
