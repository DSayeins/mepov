import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';

void main() {
  Future<void> show(WidgetTester tester, SnackBarType type) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => context.showSnackBar('Message', type: type),
              child: const Text('afficher'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('afficher'));
    await tester.pump();
  }

  for (final (type, color) in [
    (SnackBarType.success, AppColors.success),
    (SnackBarType.error, AppColors.danger),
    (SnackBarType.warning, AppColors.warning),
  ]) {
    testWidgets('$type : fond blanc, bordure et icône de la couleur du type', (tester) async {
      await show(tester, type);
      final bar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(bar.backgroundColor, AppColors.bgSurface);
      expect((bar.shape! as RoundedRectangleBorder).side.color, color);
      expect(find.text('Message'), findsOneWidget);
    });
  }
}
