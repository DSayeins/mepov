import 'package:flutter/material.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

/// Instantané d'une clôture validée : période, espèces attendues et comptées, écart, motif,
/// commentaire, auteur et heure de la clôture.
class ClosureSnapshot extends StatelessWidget {
  const ClosureSnapshot({super.key, required this.closure});

  final CashierClosure closure;

  @override
  Widget build(BuildContext context) {
    final c = closure;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppTexts.cashierHistorySnapshot.toUpperCase(), style: AppTextStyles.overline),
          const SizedBox(height: AppSpacing.sm),
          _Row(label: AppTexts.ticketZFrom, value: Convert.dateTimeToDisplay(c.periodStart)),
          _Row(label: AppTexts.ticketZTo, value: Convert.dateTimeToDisplay(c.periodEnd)),
          _Row(label: AppTexts.closureExpected, value: Convert.numberToDisplay(c.expected)),
          _Row(label: AppTexts.closureCounted, value: Convert.numberToDisplay(c.counted)),
          _Row(
            label: AppTexts.closureGap,
            value: Convert.signedNumberToDisplay(c.gap),
            color: c.gap == 0 ? AppColors.success : AppColors.danger,
          ),
          if (c.reason case final reason?) _Row(label: AppTexts.closureReason, value: reason.label),
          if (c.comment case final comment?) _Row(label: AppTexts.closureComment, value: comment),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${AppTexts.ticketZClosedBy(c.userName)} · ${Convert.dateTimeToDisplay(c.createdAt)}',
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.bodySm),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodyMedium.copyWith(color: color),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
