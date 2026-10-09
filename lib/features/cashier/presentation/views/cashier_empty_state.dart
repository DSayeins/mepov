import 'package:flutter/material.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/date_filter.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

/// Affiché quand la période sélectionnée ne contient aucune opération.
/// Avec un filtre actif, le rappelle et propose de l'effacer.
class CashierEmptyState extends StatelessWidget {
  const CashierEmptyState({super.key, required this.filter, required this.onClearFilter});

  final DateFilter filter;
  final VoidCallback onClearFilter;

  @override
  Widget build(BuildContext context) {
    final filterLabel = filter.label;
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
          if (filterLabel == null)
            Text(AppTexts.cashierEmptySubtitle, style: AppTextStyles.bodySm)
          else ...[
            Text('${AppTexts.cashierEmptyFiltered} : $filterLabel', style: AppTextStyles.bodySm),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton.icon(
              onPressed: onClearFilter,
              icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
              label: const Text(AppTexts.cashierClearFilter),
            ),
          ],
        ],
      ),
    );
  }
}
