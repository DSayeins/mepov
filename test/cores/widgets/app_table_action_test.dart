import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/widgets/app_table.dart';

void main() {
  testWidgets('Tab puis Entrée ou Espace déclenche l\'action', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppTableAction(
            icon: Icons.close_rounded,
            hoverColor: AppColors.textMuted,
            tooltip: 'Fermer',
            onTap: () => taps++,
          ),
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);

    expect(taps, 2);
  });
}
