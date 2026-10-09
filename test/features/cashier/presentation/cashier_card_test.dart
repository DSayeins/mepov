import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_card.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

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
