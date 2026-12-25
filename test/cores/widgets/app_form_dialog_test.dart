import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/widgets/app_form_dialog.dart';

void main() {
  Future<void> open(WidgetTester tester, {bool withField = false}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showFormDialog<void>(
                context: context,
                builder: (_) => AlertDialog(
                  content: withField ? const TextField(autofocus: true) : const Text('formulaire'),
                ),
              ),
              child: const Text('ouvrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
  }

  bool fieldFocused(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasPrimaryFocus;

  testWidgets('un clic à côté ne ferme pas', (tester) async {
    await open(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('Échap ferme', (tester) async {
    await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('Échap ferme aussi quand un champ a le focus', (tester) async {
    await open(tester, withField: true);
    expect(fieldFocused(tester), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('Échap ferme encore après un clic hors du champ (Windows)', (tester) async {
    await open(tester, withField: true);
    await tester.tapAt(const Offset(5, 5), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(fieldFocused(tester), isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
}
