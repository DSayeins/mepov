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
}
