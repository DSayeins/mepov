import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_stat_card.dart';

void main() {
  Future<Color?> valueColorOf(WidgetTester tester, {Color? valueColor}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppStatCard(
          label: 'Net',
          value: '-500',
          icon: Icons.account_balance_wallet_outlined,
          color: AppColors.danger,
          valueColor: valueColor,
        ),
      ),
    );
    return tester.widget<Text>(find.text('-500')).style?.color;
  }

  testWidgets('montant dans la couleur par défaut', (tester) async {
    expect(await valueColorOf(tester), AppTextStyles.amount.color);
  });

  testWidgets('montant dans la couleur demandée', (tester) async {
    expect(await valueColorOf(tester, valueColor: AppColors.danger), AppColors.danger);
  });
}
