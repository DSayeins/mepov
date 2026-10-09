import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

final _dateFmt = DateFormat('EEEE d MMMM yyyy', 'fr_FR');

/// Résumé d'une journée de caisse : encaissements, dépenses, remboursements, net et espèces attendues.
class CashierCard extends StatefulWidget {
  const CashierCard({super.key, required this.entry, required this.selected, required this.onTap});

  final CashierEntry entry;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<CashierCard> createState() => _CashierCardState();
}

class _CashierCardState extends State<CashierCard> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    final label = _dateFmt.format(e.createdAt);

    // Focusable au clavier : Tab pour le focus, Entrée ou Espace pour sélectionner.
    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap())},
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: _focused
                  ? AppColors.accent
                  : widget.selected
                  ? AppColors.accent.withValues(alpha: 0.5)
                  : _hovered
                  ? AppColors.border.withValues(alpha: 0.8)
                  : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  label[0].toUpperCase() + label.substring(1),
                  style: AppTextStyles.bodyMedium,
                ),
              ),
              _Amount(label: AppTexts.cashierPayment, value: e.payment, color: AppColors.success),
              const SizedBox(width: AppSpacing.xl),
              _Amount(label: AppTexts.cashierExpense, value: e.expense, color: AppColors.danger),
              const SizedBox(width: AppSpacing.xl),
              _Amount(label: AppTexts.cashierRefund, value: e.refund, color: AppColors.warning),
              const SizedBox(width: AppSpacing.xl),
              _Amount(
                label: AppTexts.cashierTotal,
                value: e.net,
                color: e.net >= 0 ? AppColors.success : AppColors.danger,
              ),
              const SizedBox(width: AppSpacing.xl),
              _Amount(
                label: AppTexts.cashierCardCash,
                value: e.cashBalance,
                color: e.cashBalance >= 0 ? AppColors.accent : AppColors.danger,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(label, style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
          const SizedBox(height: 2),
          Text(
            value != 0 ? Convert.numberToDisplay(value) : '—',
            style: value != 0 ? AppTextStyles.amountXs.copyWith(color: color) : AppTextStyles.bodySm,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
