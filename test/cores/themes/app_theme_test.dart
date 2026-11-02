import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/themes/app_theme.dart';

void main() {
  test('police principale : Sora pour tous les styles du thème', () {
    final theme = AppTheme.light;

    expect(AppTextStyles.fontFamily, 'Sora');
    expect(theme.textTheme.bodyMedium?.fontFamily, 'Sora');
    expect(theme.textTheme.titleLarge?.fontFamily, 'Sora');
  });

  testWidgets('un texte sans police explicite s\'affiche en Sora', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const Scaffold(body: Text('Mepov', style: AppTextStyles.body))),
    );

    final style = tester.widget<RichText>(find.descendant(of: find.text('Mepov'), matching: find.byType(RichText))).text.style;
    expect(style?.fontFamily, 'Sora');
  });
}
