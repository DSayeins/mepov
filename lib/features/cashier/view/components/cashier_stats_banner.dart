import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/themes/app_theme.dart';

// ─────────────────────────────────────────────
//  CASHIER STATS BANNER  — v2
//  4 KPI agrégés sur la période affichée
// ─────────────────────────────────────────────

class CashierStatsBanner extends StatelessWidget {
  const CashierStatsBanner({super.key, required this.cashiers});

  final List<Cashier> cashiers;

  @override
  Widget build(BuildContext context) {
    final totalPayment = cashiers.fold(0, (s, c) => s + c.payment);
    final totalExpense = cashiers.fold(0, (s, c) => s + c.expense);
    final totalRefund = cashiers.fold(0, (s, c) => s + c.refund);
    final totalBalance = cashiers.fold(0, (s, c) => s + c.total);

    return Row(
      children: [
        Expanded(
          child: _KpiCard(
            icon: FontAwesomeIcons.arrowTrendDown,
            label: 'Recettes totales',
            value: Convert.intToCurrency(totalPayment),
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: AppSpacing.sm + 2),
        Expanded(
          child: _KpiCard(
            icon: FontAwesomeIcons.arrowTrendUp,
            label: 'Dépenses totales',
            value: Convert.intToCurrency(totalExpense),
            color: AppColors.warning,
          ),
        ),
        const SizedBox(width: AppSpacing.sm + 2),
        Expanded(
          child: _KpiCard(
            icon: FontAwesomeIcons.rotateLeft,
            label: 'Remboursements',
            value: Convert.intToCurrency(totalRefund),
            color: AppColors.danger,
          ),
        ),
        const SizedBox(width: AppSpacing.sm + 2),
        Expanded(
          flex: 2,
          child: _KpiCard(
            icon: FontAwesomeIcons.sackDollar,
            label: 'Balance nette',
            value: Convert.intToCurrency(totalBalance),
            color: AppColors.accent,
            highlight: true,
            subtitle: '${cashiers.length} caisse${cashiers.length > 1 ? 's' : ''}',
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.highlight = false,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool highlight;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: highlight ? color.withValues(alpha: 0.07) : AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: highlight ? color.withValues(alpha: 0.25) : AppColors.border,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: Row(
          children: [
            // Icon box
            DecoratedBox(
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: SizedBox(
                width: 34,
                height: 34,
                child: Center(child: Icon(icon, size: 14, color: color)),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.label.copyWith(
                      fontSize: 10,
                      color: highlight ? color.withValues(alpha: 0.7) : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: highlight ? 16 : 13,
                      fontWeight: FontWeight.w700,
                      color: highlight ? color : AppColors.textPrimary,
                      height: 1,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: AppTextStyles.bodySmall.copyWith(fontSize: 10),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
