import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/widgets/app_filter_chip.dart';

void main() {
  testWidgets('Tab puis Entrée active la puce, Suppr l\'efface', (tester) async {
    var taps = 0;
    var clears = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppFilterChip(label: 'Ce mois-ci', active: true, onTap: () => taps++, onClear: () => clears++),
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);

    expect(taps, 2);
    expect(clears, 1);
  });

  testWidgets('sans croix, Suppr ne fait rien', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AppFilterChip(label: 'Hier', active: false, onTap: () {})),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    expect(tester.takeException(), isNull);
  });
}
