import 'package:flutter/material.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/cashier_summary.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/widgets/app_stat_card.dart';

/// Totaux de la période filtrée : encaissements, dépenses, remboursements, net et espèces attendues.
class CashierSummaryBar extends StatelessWidget {
  const CashierSummaryBar({super.key, required this.summary});

  final CashierSummary summary;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AppStatCard(
            label: AppTexts.cashierSummaryPayment,
            value: Convert.numberToDisplay(summary.payment),
            icon: Icons.south_west_rounded,
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: AppStatCard(
            label: AppTexts.cashierSummaryExpense,
            value: Convert.numberToDisplay(summary.expense),
            icon: Icons.north_east_rounded,
            color: AppColors.danger,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: AppStatCard(
            label: AppTexts.cashierSummaryRefund,
            value: Convert.numberToDisplay(summary.refund),
            icon: Icons.undo_rounded,
            color: AppColors.warning,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: AppStatCard(
            label: AppTexts.cashierSummaryNet,
            value: Convert.numberToDisplay(summary.net),
            icon: Icons.account_balance_wallet_outlined,
            color: summary.net >= 0 ? AppColors.success : AppColors.danger,
            valueColor: summary.net < 0 ? AppColors.danger : null,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: AppStatCard(
            label: AppTexts.cashierSummaryCash,
            value: Convert.numberToDisplay(summary.cashBalance),
            icon: Icons.payments_outlined,
            color: summary.cashBalance >= 0 ? AppColors.accent : AppColors.danger,
            valueColor: summary.cashBalance < 0 ? AppColors.danger : null,
          ),
        ),
      ],
    );
  }
}
