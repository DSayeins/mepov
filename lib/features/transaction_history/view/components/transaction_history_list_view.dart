import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/transaction_history.dart';
import 'package:mepov/cores/themes/app_theme.dart';

// ─────────────────────────────────────────────
//  TRANSACTION HISTORY LIST VIEW
// ─────────────────────────────────────────────

class TransactionHistoryListView extends StatelessWidget {
  const TransactionHistoryListView({
    super.key,
    required this.transactions,
    this.onPaymentTap,
  });

  final List<TransactionHistory> transactions;
  final ValueChanged<TransactionHistory>? onPaymentTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _TableHeader(),
        const SizedBox(height: AppSpacing.xs),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
            itemCount: transactions.length,
            itemBuilder: (_, i) => _TransactionRow(
              transaction: transactions[i],
              onPaymentTap: onPaymentTap,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  TABLE HEADER
// ─────────────────────────────────────────────

class _TableHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.bgElevated,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md + 3, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
          child: Row(
            children: [
              _col('Client / Date', flex: 3),
              _col('Type', flex: 2),
              _col('Net', flex: 2, align: TextAlign.right),
              _col('Payé', flex: 2, align: TextAlign.right),
              _col('Restant', flex: 2, align: TextAlign.right),
              _col('Statut', flex: 2, align: TextAlign.center),
              const SizedBox(width: 34),
            ],
          ),
        ),
      ),
    );
  }

  Widget _col(String label, {int flex = 1, TextAlign align = TextAlign.left}) {
    return Expanded(
      flex: flex,
      child: Text(label.toUpperCase(), textAlign: align, style: AppTextStyles.label),
    );
  }
}

// ─────────────────────────────────────────────
//  TRANSACTION ROW
// ─────────────────────────────────────────────

class _TransactionRow extends StatefulWidget {
  const _TransactionRow({required this.transaction, this.onPaymentTap});
  final TransactionHistory transaction;
  final ValueChanged<TransactionHistory>? onPaymentTap;

  @override
  State<_TransactionRow> createState() => _TransactionRowState();
}

class _TransactionRowState extends State<_TransactionRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.transaction;
    final (typeColor, typeLabel, typeIcon) = _typeInfo(t.type);
    final status = _parseStatus(t.status);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        margin: const EdgeInsets.only(bottom: AppSpacing.xs),
        decoration: BoxDecoration(
          color: _hovered ? AppColors.bgHover : AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: AppColors.border),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sm - 1),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Left accent bar ───────────────
                SizedBox(width: 3, child: ColoredBox(color: typeColor)),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ── Client + date ─────────────────
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.fullname,
                      style: AppTextStyles.bodyStrong.copyWith(fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(FontAwesomeIcons.calendar, size: 9, color: AppColors.textMuted),
                        const SizedBox(width: 4),
                        Text(Convert.dateToString(t.date), style: AppTextStyles.bodySmall),
                        if (t.username != null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          const Icon(FontAwesomeIcons.userTie, size: 9, color: AppColors.textMuted),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              t.username!,
                              style: AppTextStyles.bodySmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // ── Type badge ────────────────────
              Expanded(
                flex: 2,
                child: _TypeBadge(label: typeLabel, color: typeColor, icon: typeIcon),
              ),

              // ── Net ───────────────────────────
              Expanded(
                flex: 2,
                child: Text(
                  Convert.intToCurrency(t.net),
                  textAlign: TextAlign.right,
                  style: AppTextStyles.amount,
                ),
              ),

              // ── Payé ──────────────────────────
              Expanded(
                flex: 2,
                child: Text(
                  Convert.intToCurrency(t.paid),
                  textAlign: TextAlign.right,
                  style: AppTextStyles.amountSmall.copyWith(color: AppColors.success),
                ),
              ),

              // ── Restant ───────────────────────
              Expanded(
                flex: 2,
                child: Text(
                  Convert.intToCurrency(t.remain),
                  textAlign: TextAlign.right,
                  style: AppTextStyles.amountSmall.copyWith(
                    color: t.remain > 0 ? AppColors.warning : AppColors.textMuted,
                  ),
                ),
              ),

              // ── Statut ────────────────────────
              Expanded(
                flex: 2,
                child: Center(child: AppStatusBadge(status)),
              ),

              // ── Action ────────────────────────
              SizedBox(
                width: 34,
                child: t.remain > 0
                    ? Tooltip(
                        message: 'Enregistrer un paiement',
                        child: IconButton(
                          onPressed: widget.onPaymentTap != null ? () => widget.onPaymentTap!(t) : null,
                          icon: const Icon(FontAwesomeIcons.moneyBillTransfer, size: 11),
                          style: IconButton.styleFrom(
                            foregroundColor: AppColors.accent,
                            backgroundColor: AppColors.accentSoft,
                            padding: const EdgeInsets.all(6),
                            minimumSize: const Size(28, 28),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AppStatus _parseStatus(String status) => switch (status.toLowerCase()) {
    'payer' || 'payé' || 'valider' || 'validé' => AppStatus.paid,
    'partiel' || 'partial' => AppStatus.partial,
    _ => AppStatus.unpaid,
  };

  static (Color, String, IconData) _typeInfo(String type) => switch (type.toLowerCase()) {
    'crédit' || 'credit' => (AppColors.warning, 'Crédit', FontAwesomeIcons.handHoldingDollar),
    'vente' => (AppColors.success, 'Vente', FontAwesomeIcons.cartShopping),
    'remboursement' => (AppColors.info, 'Remboursement', FontAwesomeIcons.rotateLeft),
    _ => (AppColors.danger, type, FontAwesomeIcons.circleExclamation),
  };
}

// ─────────────────────────────────────────────
//  TYPE BADGE
// ─────────────────────────────────────────────

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.label, required this.color, required this.icon});
  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 9, color: color),
            const SizedBox(width: 5),
            Text(label, style: AppTextStyles.badge.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
