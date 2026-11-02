import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/widgets/app_form_field.dart';

void main() {
  Future<void> pumpField(WidgetTester tester, {required bool obscureText}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppFormField(
            controller: TextEditingController(text: 'secret'),
            label: AppTexts.passwordLabel,
            hint: AppTexts.passwordHint,
            obscureText: obscureText,
          ),
        ),
      ),
    );
  }

  bool obscured(WidgetTester tester) => tester.widget<EditableText>(find.byType(EditableText)).obscureText;

  testWidgets('mot de passe : masqué par défaut, le bouton l\'affiche puis le masque', (tester) async {
    await pumpField(tester, obscureText: true);
    expect(obscured(tester), isTrue);

    await tester.tap(find.byTooltip(AppTexts.passwordShow));
    await tester.pump();
    expect(obscured(tester), isFalse);

    await tester.tap(find.byTooltip(AppTexts.passwordHide));
    await tester.pump();
    expect(obscured(tester), isTrue);
  });

  testWidgets('champ ordinaire : pas de bouton d\'affichage', (tester) async {
    await pumpField(tester, obscureText: false);

    expect(find.byTooltip(AppTexts.passwordShow), findsNothing);
    expect(obscured(tester), isFalse);
  });
}
