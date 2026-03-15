import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/credit_data.dart';
import 'package:mepov/cores/themes/app_theme.dart';

// ─────────────────────────────────────────────
//  OVERDUE CREDIT SECTION
//  Affiche un bandeau d'alerte si des crédits
//  ont plus de 30 jours de retard.
// ─────────────────────────────────────────────

class OverdueCreditSection extends StatelessWidget {
  const OverdueCreditSection({super.key, required this.credits});

  final List<CreditData> credits;

  @override
  Widget build(BuildContext context) {
    if (credits.isEmpty) return const SizedBox.shrink();

    final totalRemain = credits.fold(0, (s, c) => s + c.remain);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.25)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── En-tête ──────────────────────
            Row(
              children: [
                const Icon(FontAwesomeIcons.triangleExclamation, size: 13, color: AppColors.danger),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    '${credits.length} crédit${credits.length > 1 ? 's' : ''} en retard (> 30 jours)',
                    style: AppTextStyles.bodyStrong.copyWith(fontSize: 12, color: AppColors.danger),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                    child: Text(
                      Convert.intToCurrency(totalRemain),
                      style: AppTextStyles.bodyStrong.copyWith(fontSize: 11, color: AppColors.danger),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.sm),
            const Divider(color: AppColors.danger, height: 1),
            const SizedBox(height: AppSpacing.sm),

            // ── Liste (max 4 lignes) ─────────
            ...credits.take(4).map((c) => _CreditRow(credit: c)),

            if (credits.length > 4) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                '+ ${credits.length - 4} autre${credits.length - 4 > 1 ? 's' : ''}…',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.danger),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CREDIT ROW
// ─────────────────────────────────────────────

class _CreditRow extends StatelessWidget {
  const _CreditRow({required this.credit});
  final CreditData credit;

  int get _daysLate {
    return DateTime.now().difference(credit.date).inDays;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          const Icon(FontAwesomeIcons.user, size: 10, color: AppColors.textMuted),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              credit.fullname,
              style: AppTextStyles.body.copyWith(fontSize: 11),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '$_daysLate j',
            style: AppTextStyles.bodySmall.copyWith(
              fontSize: 10,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            Convert.intToCurrency(credit.remain),
            style: AppTextStyles.bodyStrong.copyWith(fontSize: 11, color: AppColors.danger),
          ),
        ],
      ),
    );
  }
}
