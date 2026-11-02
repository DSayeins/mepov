import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_table.dart';
import 'package:mepov/features/sale/presentation/bloc/sale_bloc.dart';

// ─────────────────────────────────────────────
//  SALE DETAIL PANEL
// ─────────────────────────────────────────────

class SaleDetailPanel extends StatelessWidget {
  const SaleDetailPanel({super.key, required this.sale, required this.onClose});

  final Sale sale;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 460,
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        border: Border(left: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const Divider(height: 1),
          Expanded(child: _buildItems()),
          if (sale.payments != null && sale.payments!.isNotEmpty) ...[Expanded(child: _buildPayments())],
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.md, AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_formatDate(sale.createdAt), style: AppTextStyles.h3),
                if (sale.userName case final name?) Text(AppTexts.saleBy(name), style: AppTextStyles.bodySm),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Text(Convert.numberToDisplay(sale.total), style: AppTextStyles.amount),
                    const SizedBox(width: AppSpacing.sm),
                    SaleTypeBadge(type: sale.type),
                    const SizedBox(width: AppSpacing.xs),
                    SaleStatusBadge(status: sale.status),
                  ],
                ),
                if (sale.discount > 0)
                  Text(
                    '${AppTexts.saleSubtotal} ${Convert.numberToDisplay(sale.subtotal)} · '
                    '${AppTexts.saleGlobalDiscount} -${Convert.numberToDisplay(sale.discount)}',
                    style: AppTextStyles.bodySm,
                  ),
                if (sale.client != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(sale.client!.name, style: AppTextStyles.bodyMedium),
                  if (sale.client!.phone != null) Text(sale.client!.phone!, style: AppTextStyles.bodySm),
                ],
              ],
            ),
          ),
          AppTableAction(
            icon: Icons.print_outlined,
            hoverColor: AppColors.accent,
            tooltip: AppTexts.saleTicketPrint,
            onTap: () => context.read<SaleBloc>().add(PrintSaleTicketRequested(sale)),
          ),
          AppTableAction(icon: Icons.close_rounded, hoverColor: AppColors.textMuted, onTap: onClose),
        ],
      ),
    );
  }

  Widget _buildItems() {
    final items = sale.items;
    if (items == null) return const Center(child: CircularProgressIndicator());
    return _buildItemList(items);
  }

  Widget _buildItemList(List<SaleItem> items) {
    if (items.isEmpty) {
      return Center(child: Text(AppTexts.noData, style: AppTextStyles.bodySm));
    }
    return Column(
      children: [
        _buildItemHeader(),
        const Divider(height: 1),
        Expanded(
          child: ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.divider),
            itemBuilder: (_, i) => _SaleItemRow(item: items[i]),
          ),
        ),
      ],
    );
  }

  Widget _buildItemHeader() {
    return Container(
      height: 36,
      color: AppColors.bgElevated,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              AppTexts.saleItemProduct.toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.8,
              ),
            ),
          ),
          SizedBox(
            width: 36,
            child: Text(
              AppTexts.saleItemQty.toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.8,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(
            width: 72,
            child: Text(
              AppTexts.saleItemUnitPrice.toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.8,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          SizedBox(
            width: 72,
            child: Text(
              AppTexts.saleDiscount.toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.8,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          SizedBox(
            width: 72,
            child: Text(
              AppTexts.saleItemSubtotal.toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.8,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayments() {
    final payments = sale.payments!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 36,
          color: AppColors.bgElevated,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  AppTexts.salePayments.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              SizedBox(
                width: 100,
                child: Text(
                  AppTexts.salePaymentMethod.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                    letterSpacing: 0.8,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
              SizedBox(
                width: 72,
                child: Text(
                  AppTexts.saleTotal.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                    letterSpacing: 0.8,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.separated(
            itemCount: payments.length,
            separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.divider),
            itemBuilder: (_, i) => _PaymentRow(payment: payments[i]),
          ),
        ),
      ],
    );
  }

  static String _formatDate(DateTime dt) => DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(dt);
}

// ─────────────────────────────────────────────
//  TYPE BADGE
// ─────────────────────────────────────────────

class SaleTypeBadge extends StatelessWidget {
  const SaleTypeBadge({super.key, required this.type});

  final SaleType type;

  @override
  Widget build(BuildContext context) {
    final (String label, Color color, Color bg) = switch (type) {
      SaleType.sale   => (AppTexts.saleCaisse, AppColors.accent, AppColors.accentSoft),
      SaleType.credit => (AppTexts.saleCredit, AppColors.warning, AppColors.warningSoft),
      SaleType.refund => (AppTexts.saleRefund, AppColors.danger, AppColors.dangerSoft),
    };

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.sm)),
        child: Text(
          label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  STATUS BADGE
// ─────────────────────────────────────────────

class SaleStatusBadge extends StatelessWidget {
  const SaleStatusBadge({super.key, required this.status});

  final SaleStatus status;

  @override
  Widget build(BuildContext context) {
    final (String label, Color color, Color bg) = switch (status) {
      SaleStatus.completed => (AppTexts.saleCompleted, AppColors.success, AppColors.successSoft),
      SaleStatus.deferred => (AppTexts.saleDeferred, AppColors.warning, AppColors.warningSoft),
    };

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.sm)),
        child: Text(
          label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PAYMENT ROW
// ─────────────────────────────────────────────

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.payment});

  final Payment payment;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(payment.createdAt), style: AppTextStyles.body),
          ),
          SizedBox(
            width: 100,
            child: Text(_methodLabel(payment.paymentMethod), style: AppTextStyles.bodySm, textAlign: TextAlign.right),
          ),
          SizedBox(
            width: 72,
            child: Text(
              Convert.numberToDisplay(payment.amount),
              style: AppTextStyles.amount.copyWith(color: AppColors.accent),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  static String _methodLabel(PaymentMethod m) => switch (m) {
    PaymentMethod.cash => AppTexts.saleCash,
    PaymentMethod.card => AppTexts.saleCard,
    PaymentMethod.nita => AppTexts.saleNita,
    PaymentMethod.amana => AppTexts.saleAmana,
    PaymentMethod.wave => AppTexts.saleWave,
  };
}

// ─────────────────────────────────────────────
//  SALE ITEM ROW
// ─────────────────────────────────────────────

class _SaleItemRow extends StatelessWidget {
  const _SaleItemRow({required this.item});

  final SaleItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(item.productName, style: AppTextStyles.bodyMedium, overflow: TextOverflow.ellipsis),
          ),
          SizedBox(
            width: 36,
            child: Text('${item.quantity}', style: AppTextStyles.amountXs, textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 72,
            child: Text(
              Convert.numberToDisplay(item.unitPrice),
              style: AppTextStyles.amountXs,
              textAlign: TextAlign.right,
            ),
          ),
          SizedBox(
            width: 72,
            child: Text(
              item.reduction > 0 ? '-${Convert.numberToDisplay(item.reduction)}' : '—',
              style: item.reduction > 0
                  ? AppTextStyles.amountXs.copyWith(color: AppColors.warning)
                  : AppTextStyles.amountXs.copyWith(color: AppColors.textMuted),
              textAlign: TextAlign.right,
            ),
          ),
          SizedBox(
            width: 72,
            child: Text(
              Convert.numberToDisplay(item.subtotal),
              style: AppTextStyles.amount.copyWith(color: AppColors.accent),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
