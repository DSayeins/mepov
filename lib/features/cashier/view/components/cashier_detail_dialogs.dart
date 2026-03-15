import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/refund.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/features/cashier/view/bloc/cashier_bloc.dart';

// ─────────────────────────────────────────────
//  CASHIER DETAIL DIALOGS
//  Dépenses · Paiements · Remboursements
// ─────────────────────────────────────────────

class CashierExpensesDialog extends StatelessWidget {
  const CashierExpensesDialog({super.key, required this.cashier, required this.expenses});

  final Cashier cashier;
  final List<Expense> expenses;

  @override
  Widget build(BuildContext context) {
    final total = expenses.fold(0, (s, e) => s + e.amount);

    return _CashierDetailDialog(
      cashier: cashier,
      title: 'Dépenses',
      icon: FontAwesomeIcons.arrowUp,
      color: AppColors.warning,
      total: total,
      itemCount: expenses.length,
      itemBuilder: (_, i) => _DialogItem(
        label: expenses[i].description,
        sublabel: null,
        value: expenses[i].amount,
        color: AppColors.warning,
      ),
      onExport: () {
        context.read<CashierBloc>().add(CashierExportExpenses(cashier, expenses));
        Navigator.pop(context);
      },
    );
  }
}

class CashierPaymentsDialog extends StatelessWidget {
  const CashierPaymentsDialog({super.key, required this.cashier, required this.payments});

  final Cashier cashier;
  final List<Payment> payments;

  @override
  Widget build(BuildContext context) {
    final total = payments.fold(0, (s, p) => s + p.amount);

    return _CashierDetailDialog(
      cashier: cashier,
      title: 'Paiements',
      icon: FontAwesomeIcons.coins,
      color: AppColors.success,
      total: total,
      itemCount: payments.length,
      itemBuilder: (_, i) => _DialogItem(
        label: payments[i].method,
        sublabel: 'Vente #${payments[i].saleId}',
        value: payments[i].amount,
        color: AppColors.success,
      ),
      onExport: () {
        context.read<CashierBloc>().add(CashierExportPayments(cashier, payments));
        Navigator.pop(context);
      },
    );
  }
}

class CashierRefundsDialog extends StatelessWidget {
  const CashierRefundsDialog({super.key, required this.cashier, required this.refunds});

  final Cashier cashier;
  final List<Refund> refunds;

  @override
  Widget build(BuildContext context) {
    final total = refunds.fold(0, (s, r) => s + r.net);

    return _CashierDetailDialog(
      cashier: cashier,
      title: 'Remboursements',
      icon: FontAwesomeIcons.rotateLeft,
      color: AppColors.danger,
      total: total,
      itemCount: refunds.length,
      itemBuilder: (_, i) => _DialogItem(
        label: refunds[i].description,
        sublabel: 'Brut ${Convert.intToCurrency(refunds[i].brut)}',
        value: refunds[i].net,
        color: AppColors.danger,
      ),
      onExport: () {
        context.read<CashierBloc>().add(CashierExportRefunds(cashier, refunds));
        Navigator.pop(context);
      },
    );
  }
}

// ─────────────────────────────────────────────
//  BASE DIALOG
// ─────────────────────────────────────────────

class _CashierDetailDialog extends StatelessWidget {
  const _CashierDetailDialog({
    required this.cashier,
    required this.title,
    required this.icon,
    required this.color,
    required this.total,
    required this.itemCount,
    required this.itemBuilder,
    required this.onExport,
  });

  final Cashier cashier;
  final String title;
  final IconData icon;
  final Color color;
  final int total;
  final int itemCount;
  final Widget Function(BuildContext, int) itemBuilder;
  final VoidCallback? onExport;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.bgSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
      child: SizedBox(
        width: 520,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Entête ──────────────────────
              Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: Center(child: Icon(icon, size: 16, color: color)),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Caisse ${cashier.number}',
                        style: const TextStyle(fontFamily: 'Sora', fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(FontAwesomeIcons.xmark, size: 14),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.bgElevated,
                      foregroundColor: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: AppSpacing.md),

              // ── Contenu ─────────────────────
              if (itemCount == 0)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Center(
                    child: Text(
                      'Aucun enregistrement',
                      style: TextStyle(fontFamily: 'Sora', fontSize: 13, color: AppColors.textMuted),
                    ),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: itemCount,
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: itemBuilder,
                  ),
                ),

              // ── Total ───────────────────────
              if (itemCount > 0) ...[
                const SizedBox(height: AppSpacing.md),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      Convert.intToCurrency(total),
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: AppSpacing.lg),

              // ── Export ──────────────────────
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: itemCount > 0 ? onExport : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.bgElevated,
                    disabledForegroundColor: AppColors.textMuted,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  ),
                  icon: const Icon(FontAwesomeIcons.fileExport, size: 14),
                  label: const Text('Exporter en Excel', style: TextStyle(fontFamily: 'Sora', fontSize: 13)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  DIALOG ITEM
// ─────────────────────────────────────────────

class _DialogItem extends StatelessWidget {
  const _DialogItem({required this.label, required this.sublabel, required this.value, required this.color});

  final String label;
  final String? sublabel;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontFamily: 'Sora', fontSize: 13, color: AppColors.textPrimary)),
                  if (sublabel != null)
                    Text(sublabel!, style: const TextStyle(fontFamily: 'Sora', fontSize: 11, color: AppColors.textMuted)),
                ],
              ),
            ),
            Text(
              Convert.intToCurrency(value),
              style: TextStyle(fontFamily: 'Sora', fontSize: 13, fontWeight: FontWeight.w700, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
