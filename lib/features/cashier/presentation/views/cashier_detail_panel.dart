import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_table.dart';
import 'package:mepov/features/cashier/presentation/bloc/cashier_bloc.dart';
import 'package:mepov/features/cashier/presentation/views/closure_snapshot.dart';
import 'package:mepov/features/sale/presentation/views/sale_detail_panel.dart';

// ─────────────────────────────────────────────
//  CASHIER DETAIL PANEL
// ─────────────────────────────────────────────

class CashierDetailPanel extends StatelessWidget {
  const CashierDetailPanel({super.key, required this.entry, required this.onClose, this.closure});

  final CashierEntry entry;
  final VoidCallback onClose;

  /// Clôture de la caisse affichée : instantané et réimpression du ticket Z.
  final CashierClosure? closure;

  static final _timeFmt = DateFormat('HH:mm', 'fr_FR');

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.bgSurface,
        border: Border(left: BorderSide(color: AppColors.border)),
      ),
      child: SizedBox(
        width: 460,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const Divider(height: 1),
            _buildSummary(),
            const Divider(height: 1),
            Expanded(child: _buildContent(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.md, AppSpacing.lg),
      child: Row(
        children: [
          Expanded(
            child: Text(
              switch (closure) {
                final closure? => AppTexts.ticketZName(closure.number),
                null => Convert.dayToDisplay(entry.createdAt),
              },
              style: AppTextStyles.h3,
            ),
          ),
          AppTableAction(
            icon: Icons.close_rounded,
            hoverColor: AppColors.textMuted,
            tooltip: AppTexts.close,
            onTap: onClose,
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
      child: Row(
        children: [
          _SummaryChip(
            label: AppTexts.cashierPayment,
            value: entry.payment,
            color: AppColors.success,
            bg: AppColors.successSoft,
          ),
          const SizedBox(width: AppSpacing.sm),
          _SummaryChip(
            label: AppTexts.cashierExpense,
            value: entry.expense,
            color: AppColors.danger,
            bg: AppColors.dangerSoft,
          ),
          const SizedBox(width: AppSpacing.sm),
          _SummaryChip(
            label: AppTexts.cashierRefund,
            value: entry.refund,
            color: AppColors.warning,
            bg: AppColors.warningSoft,
          ),
          const SizedBox(width: AppSpacing.sm),
          _SummaryChip(
            label: AppTexts.cashierTotal,
            value: entry.net,
            color: entry.net >= 0 ? AppColors.success : AppColors.danger,
            bg: entry.net >= 0 ? AppColors.successSoft : AppColors.dangerSoft,
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return ListView(
      children: [
        if (closure case final closure?) ...[
          ClosureSnapshot(closure: closure),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
            child: OutlinedButton.icon(
              onPressed: () => context.read<CashierBloc>().add(TicketZReprintRequested(closure)),
              icon: const Icon(Icons.print_rounded, size: 16),
              label: const Text(AppTexts.closurePrint),
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
        ],
        if (entry.paymentsByMethod.isNotEmpty) ...[
          _SectionHeader(title: AppTexts.cashierByMethod, count: entry.paymentsByMethod.length),
          for (final method in PaymentMethod.values)
            if (entry.paymentsByMethod[method] case final amount?)
              _AmountRow(label: method.label, value: amount, color: AppColors.success),
          _AmountRow(
            label: AppTexts.cashierCashBalance,
            value: entry.cashBalance,
            color: entry.cashBalance >= 0 ? AppColors.accent : AppColors.danger,
            emphasized: true,
          ),
          const Divider(height: 1, color: AppColors.divider),
        ],
        if (entry.saleItems.isNotEmpty) ...[
          _SectionHeader(
            title: AppTexts.cashierDetailSales,
            count: entry.saleItems.length,
          ),
          ...entry.saleItems.map((s) => _SaleRow(sale: s, timeFmt: _timeFmt)),
        ],
        if (entry.refundItems.isNotEmpty) ...[
          _SectionHeader(
            title: AppTexts.cashierDetailRefunds,
            count: entry.refundItems.length,
          ),
          ...entry.refundItems.map((s) => _SaleRow(sale: s, timeFmt: _timeFmt, isRefund: true)),
        ],
        if (entry.expenseItems.isNotEmpty) ...[
          _SectionHeader(
            title: AppTexts.cashierDetailExpenses,
            count: entry.expenseItems.length,
          ),
          ...entry.expenseItems.map((e) => _ExpenseRow(expense: e, timeFmt: _timeFmt)),
        ],
        if (entry.saleItems.isEmpty && entry.refundItems.isEmpty && entry.expenseItems.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Center(
              child: Text(AppTexts.cashierDetailEmpty, style: AppTextStyles.bodySm),
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  SUMMARY CHIP
// ─────────────────────────────────────────────

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });

  final String label;
  final int value;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.sm)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // « Remboursement » est un peu trop long : réduit plutôt que coupé en plein mot.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, style: AppTextStyles.caption.copyWith(color: color)),
              ),
              const SizedBox(height: 2),
              Text(
                Convert.numberToDisplay(value),
                style: AppTextStyles.amountXs.copyWith(color: color),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  AMOUNT ROW
// ─────────────────────────────────────────────

class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.label, required this.value, required this.color, this.emphasized = false});

  final String label;
  final int value;
  final Color color;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(child: Text(label, style: emphasized ? AppTextStyles.bodyMedium : AppTextStyles.bodySm)),
          Text(Convert.numberToDisplay(value), style: AppTextStyles.amount.copyWith(color: color)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  SECTION HEADER
// ─────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.bgElevated,
      child: SizedBox(
        height: 36,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Row(
            children: [
              Text(
                title.toUpperCase(),
                style: AppTextStyles.columnLabel.copyWith(fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8),
              ),
              const SizedBox(width: AppSpacing.sm),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.bgSurface,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: AppColors.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
                  child: Text(
                    '$count',
                    style: AppTextStyles.badge.copyWith(fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                  ),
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
//  SALE ROW
// ─────────────────────────────────────────────

class _SaleRow extends StatelessWidget {
  const _SaleRow({required this.sale, required this.timeFmt, this.isRefund = false});

  final Sale sale;
  final DateFormat timeFmt;
  final bool isRefund;

  @override
  Widget build(BuildContext context) {
    final items = sale.items ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
          child: Row(
            children: [
              Text(timeFmt.format(sale.createdAt), style: AppTextStyles.bodySm),
              const SizedBox(width: AppSpacing.sm),
              if (!isRefund) SaleTypeBadge(type: sale.type),
              const Spacer(),
              Text(
                Convert.numberToDisplay(sale.total),
                style: AppTextStyles.amount.copyWith(
                  color: isRefund ? AppColors.warning : AppColors.success,
                ),
              ),
            ],
          ),
        ),
        if (items.isNotEmpty)
          ...items.map((item) => _SaleItemSubRow(item: item)),
        const Divider(height: 1, color: AppColors.divider),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  SALE ITEM SUB-ROW
// ─────────────────────────────────────────────

class _SaleItemSubRow extends StatelessWidget {
  const _SaleItemSubRow({required this.item});

  final SaleItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.xxl,
        right: AppSpacing.xl,
        bottom: AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.productName,
                  style: AppTextStyles.bodySm,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '× ${item.quantity}',
                style: AppTextStyles.bodySm.copyWith(color: AppColors.textMuted),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                width: 80,
                child: Text(
                  Convert.numberToDisplay(item.quantity * item.unitPrice),
                  style: AppTextStyles.amountXs.copyWith(
                    color: item.reduction > 0 ? AppColors.textMuted : AppColors.textSecondary,
                    decoration: item.reduction > 0 ? TextDecoration.lineThrough : null,
                    decorationColor: AppColors.textMuted,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          if (item.reduction > 0)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    AppTexts.saleDiscount,
                    style: AppTextStyles.caption.copyWith(color: AppColors.danger),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  SizedBox(
                    width: 80,
                    child: Text(
                      '− ${Convert.numberToDisplay(item.reduction)}',
                      style: AppTextStyles.caption.copyWith(color: AppColors.danger),
                      textAlign: TextAlign.right,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text('=', style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
                  const SizedBox(width: AppSpacing.sm),
                  SizedBox(
                    width: 80,
                    child: Text(
                      Convert.numberToDisplay(item.subtotal),
                      style: AppTextStyles.amountXs.copyWith(color: AppColors.textSecondary),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  EXPENSE ROW
// ─────────────────────────────────────────────

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({required this.expense, required this.timeFmt});

  final Expense expense;
  final DateFormat timeFmt;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
          child: Row(
            children: [
              Text(timeFmt.format(expense.createdAt), style: AppTextStyles.bodySm),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(expense.category, style: AppTextStyles.bodyMedium, overflow: TextOverflow.ellipsis),
                    if (expense.description != null)
                      Text(
                        expense.description!,
                        style: AppTextStyles.bodySm,
                        overflow: TextOverflow.ellipsis,
                      ),
                    Text(
                      expense.paymentMethod.label,
                      style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                Convert.numberToDisplay(expense.amount),
                style: AppTextStyles.amount.copyWith(color: AppColors.danger),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
      ],
    );
  }
}
