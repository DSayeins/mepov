import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/app_confirm_dialog.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/features/sale/presentation/views/sale_payment_parts.dart';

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

  test('échelle des titres : h1 > h2 > h3, rapport d\'au moins 1,2 entre deux niveaux', () {
    expect([AppTextStyles.h1.fontSize, AppTextStyles.h2.fontSize, AppTextStyles.h3.fontSize], [24, 20, 16]);
    expect(AppTextStyles.h1.fontSize! / AppTextStyles.h2.fontSize!, greaterThanOrEqualTo(1.2));
    expect(AppTextStyles.h2.fontSize! / AppTextStyles.h3.fontSize!, greaterThanOrEqualTo(1.2));
  });

  test('titres de section de la barre latérale : 11 px, contraste AA (4,5:1) sur le fond sombre', () {
    final fg = Color.alphaBlend(AppColors.sidebarSectionTitle, AppColors.sidebarBg).computeLuminance();
    final bg = AppColors.sidebarBg.computeLuminance();
    expect(AppTextStyles.navSection.fontSize, 11);
    expect((fg + 0.05) / (bg + 0.05), greaterThanOrEqualTo(4.5));
  });

  testWidgets("libellés des boutons en Sora", (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Column(
            children: [
              FilledButton(onPressed: () {}, child: const Text('Valider')),
              OutlinedButton(onPressed: () {}, child: const Text('Exporter')),
              TextButton(onPressed: () {}, child: const Text('Annuler')),
            ],
          ),
        ),
      ),
    );

    for (final label in ['Valider', 'Exporter', 'Annuler']) {
      final text = tester.widget<RichText>(find.descendant(of: find.text(label), matching: find.byType(RichText))).text;
      expect(text.style?.fontFamily, 'Sora', reason: label);
    }
  });

  testWidgets('fenêtre de confirmation, message et mode de paiement en Sora', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (c) {
              context = c;
              return SalePaymentLine(
                method: PaymentMethod.cash,
                controller: TextEditingController(),
                onMethodChanged: (_) {},
                onAmountChanged: () {},
              );
            },
          ),
        ),
      ),
    );
    context.showSnackBar('Exporté');
    showConfirmDialog(context: context, title: 'Supprimer', message: 'Sans retour possible', onConfirm: () {});
    await tester.pumpAndSettle();

    for (final label in [PaymentMethod.cash.label, 'Exporté', 'Supprimer', 'Sans retour possible']) {
      final text = tester.widget<RichText>(find.descendant(of: find.text(label), matching: find.byType(RichText)).first).text;
      expect(text.style?.fontFamily, 'Sora', reason: label);
    }
  });

  testWidgets('un texte sans police explicite s\'affiche en Sora', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const Scaffold(body: Text('Mepov', style: AppTextStyles.body))),
    );

    final style = tester.widget<RichText>(find.descendant(of: find.text('Mepov'), matching: find.byType(RichText))).text.style;
    expect(style?.fontFamily, 'Sora');
  });
}
