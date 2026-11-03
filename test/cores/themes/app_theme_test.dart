import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/themes/app_theme.dart';

void main() {
  test('police principale : Sora pour tous les styles du thème', () {
    final theme = AppTheme.light;

    expect(AppTextStyles.fontFamily, 'Sora');
    expect(theme.textTheme.bodyMedium?.fontFamily, 'Sora');
    expect(theme.textTheme.titleLarge?.fontFamily, 'Sora');
  });

  testWidgets('FilledButton : coins de 8 et accent, comme les champs (pas de pilule Material 3)', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: FilledButton(onPressed: () {}, child: const Text('Valider'))),
      ),
    );

    final material = tester.widget<Material>(
      find.descendant(of: find.byType(FilledButton), matching: find.byType(Material)).first,
    );
    expect(material.shape, RoundedRectangleBorder(borderRadius: AppRadius.small));
    expect(material.color, AppColors.accent);
  });

  testWidgets('un texte sans police explicite s\'affiche en Sora', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const Scaffold(body: Text('Mepov', style: AppTextStyles.body))),
    );

    final style = tester.widget<RichText>(find.descendant(of: find.text('Mepov'), matching: find.byType(RichText))).text.style;
    expect(style?.fontFamily, 'Sora');
  });
}
