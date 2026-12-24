import 'package:flutter/material.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

/// Résumé d'une caisse (ou d'une journée d'avant la mise en service) : encaissements, dépenses,
/// remboursements, net et espèces attendues.
class CashierCard extends StatefulWidget {
  const CashierCard({
    super.key,
    required this.entry,
    required this.selected,
    required this.onTap,
    this.closure,
    this.isCurrent = false,
  });

  final CashierEntry entry;
  final bool selected;
  final VoidCallback onTap;

  /// Clôture de la caisse : titre « Z n°… », période et badge d'écart.
  final CashierClosure? closure;

  /// Caisse en cours : titre « Caisse en cours depuis … » et badge « Ouverte ».
  final bool isCurrent;

  @override
  State<CashierCard> createState() => _CashierCardState();
}

class _CashierCardState extends State<CashierCard> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;

    // Focusable au clavier : Tab pour le focus, Entrée ou Espace pour sélectionner.
    return Semantics(
      container: true,
      button: true,
      selected: widget.selected,
      child: FocusableActionDetector(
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
            child: LayoutBuilder(
              builder: (context, constraints) {
                final date = _buildTitle();
                final amounts = [
                  _Amount(label: AppTexts.cashierPayment, value: e.payment, color: AppColors.success),
                  _Amount(label: AppTexts.cashierExpense, value: e.expense, color: AppColors.danger),
                  _Amount(label: AppTexts.cashierRefund, value: e.refund, color: AppColors.warning),
                  _Amount(
                    label: AppTexts.cashierTotal,
                    value: e.net,
                    color: e.net >= 0 ? AppColors.success : AppColors.danger,
                  ),
                  _Amount(
                    label: AppTexts.cashierCardCash,
                    value: e.cashBalance,
                    color: e.cashBalance >= 0 ? AppColors.accent : AppColors.danger,
                  ),
                ];

                // Une ligne : la date puis des colonnes de largeur fixe, alignées d'une carte à l'autre.
                if (constraints.maxWidth >= _minSingleLineWidth) {
                  return Row(
                    children: [
                      Expanded(child: date),
                      for (final (i, amount) in amounts.indexed) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.xl),
                        SizedBox(width: _amountWidth, child: amount),
                      ],
                    ],
                  );
                }

                // Trop étroit (panneau de détail ouvert) : la date au-dessus, les montants en dessous.
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    date,
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        for (final (i, amount) in amounts.indexed) ...[
                          if (i > 0) const SizedBox(width: AppSpacing.sm),
                          Expanded(child: amount),
                        ],
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Titre de la carte : caisse en cours, caisse clôturée ou journée d'avant la mise en service.
  Widget _buildTitle() {
    final closure = widget.closure;
    if (closure != null) {
      final (String badge, Color color, Color bg) = closure.gap == 0
          ? (AppTexts.cashierHistoryJust, AppColors.success, AppColors.successSoft)
          : (
              AppTexts.cashierHistoryGap(Convert.signedNumberToDisplay(closure.gap)),
              AppColors.danger,
              AppColors.dangerSoft,
            );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TitleRow(title: AppTexts.ticketZName(closure.number), badge: _Badge(label: badge, color: color, bg: bg)),
          const SizedBox(height: 2),
          Text(
            AppTexts.cashierHistoryPeriod(
              Convert.dateTimeToDisplay(closure.periodStart),
              Convert.dateTimeToDisplay(closure.periodEnd),
            ),
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      );
    }
    if (widget.isCurrent) {
      return _TitleRow(
        title: AppTexts.closureSince(Convert.dateTimeToDisplay(widget.entry.createdAt)),
        badge: const _Badge(label: AppTexts.cashierHistoryOpen, color: AppColors.accent, bg: AppColors.accentSoft),
      );
    }
    return Text(Convert.dayToDisplay(widget.entry.createdAt), style: AppTextStyles.bodyMedium);
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.title, required this.badge});

  final String title;
  final Widget badge;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(title, style: AppTextStyles.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(width: AppSpacing.sm),
        badge,
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color, required this.bg});

  final String label;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: Text(label, style: AppTextStyles.captionMedium.copyWith(color: color)),
    );
  }
}

const double _amountWidth = 110;

/// Cinq colonnes de montants et leurs espacements, plus la place d'une date longue
/// (« Mercredi 30 septembre 2026 »).
const double _minSingleLineWidth = 5 * _amountWidth + 4 * AppSpacing.xl + 220;

class _Amount extends StatelessWidget {
  const _Amount({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          value != 0 ? Convert.numberToDisplay(value) : '—',
          style: value != 0 ? AppTextStyles.amountXs.copyWith(color: color) : AppTextStyles.bodySm,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
