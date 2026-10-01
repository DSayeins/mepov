import 'package:flutter/material.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

/// Affiché quand la période sélectionnée ne contient aucune opération.
class CashierEmptyState extends StatelessWidget {
  const CashierEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.bgElevated,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: const SizedBox(
              width: 56,
              height: 56,
              child: Icon(Icons.account_balance_wallet_outlined, size: 24, color: AppColors.textMuted),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(AppTexts.cashierEmptyTitle, style: AppTextStyles.h3),
          const SizedBox(height: AppSpacing.sm),
          Text(AppTexts.cashierEmptySubtitle, style: AppTextStyles.bodySm),
        ],
      ),
    );
  }
}
