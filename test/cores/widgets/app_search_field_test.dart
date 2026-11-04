import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/widgets/app_search_field.dart';

void main() {
  Future<List<String>> pump(
    WidgetTester tester, {
    bool Function(String)? onSubmitted,
    VoidCallback? onEscapeAbove,
    double? width = 260,
  }) async {
    final changes = <String>[];
    Widget field = AppSearchField(
      onChanged: changes.add,
      autofocus: true,
      width: width,
      onSubmitted: onSubmitted,
    );
    if (onEscapeAbove != null) {
      field = CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): onEscapeAbove},
        child: field,
      );
    }
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: field))));
    await tester.pump();
    return changes;
  }

  bool hasFocus(WidgetTester tester) => tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus;

  testWidgets('autofocus : le champ reçoit le focus', (tester) async {
    await pump(tester);
    expect(hasFocus(tester), isTrue);
  });

  testWidgets('la croix apparaît avec du texte et vide la recherche', (tester) async {
    final changes = await pump(tester);
    expect(find.byTooltip(AppTexts.searchClear), findsNothing);

    await tester.enterText(find.byType(TextField), 'riz');
    await tester.pump();
    await tester.tap(find.byTooltip(AppTexts.searchClear));
    await tester.pump();

    expect(changes.last, '');
    expect(find.text('riz'), findsNothing);
    expect(find.byTooltip(AppTexts.searchClear), findsNothing);
  });

  testWidgets("Échap vide la recherche sans quitter le champ", (tester) async {
    var escapedAbove = false;
    final changes = await pump(tester, onEscapeAbove: () => escapedAbove = true);

    await tester.enterText(find.byType(TextField), 'riz');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(changes.last, '');
    expect(hasFocus(tester), isTrue);
    expect(escapedAbove, isFalse);
  });

  testWidgets("Échap sur un champ vide remonte au parent (fermeture d'un dialogue)", (tester) async {
    var escapedAbove = false;
    await pump(tester, onEscapeAbove: () => escapedAbove = true);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(escapedAbove, isTrue);
  });

  testWidgets('Entrée : vide la recherche si onSubmitted retourne vrai, et garde le focus', (tester) async {
    final submitted = <String>[];
    final changes = await pump(tester, onSubmitted: (q) {
      submitted.add(q);
      return q == '123';
    });

    await tester.enterText(find.byType(TextField), '12');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.text('12'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '123');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(submitted, ['12', '123']);
    expect(changes.last, '');
    expect(find.text('123'), findsNothing);
    expect(hasFocus(tester), isTrue);
  });

  testWidgets('width null : occupe toute la largeur disponible', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(width: 400, child: AppSearchField(onChanged: _ignore, width: null)),
        ),
      ),
    );
    expect(tester.getSize(find.byType(AppSearchField)).width, 400);
  });
}

void _ignore(String _) {}
