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

  Widget _buildItems() {
    final items = sale.items;
    if (items == null) return const Center(child: CircularProgressIndicator(semanticsLabel: AppTexts.loading));
    return _buildItemList(items);
  }

  Widget _buildItemList(List<SaleItem> items) {
    return AppTable<SaleItem>(
      compact: true,
      rowHeight: 40,
      items: items,
      columns: [
        AppTableColumn(
          label: AppTexts.saleItemProduct,
          flex: 1,
          cellBuilder: (i) => Text(i.productName, style: AppTextStyles.bodyMedium, overflow: TextOverflow.ellipsis),
        ),
        AppTableColumn(
          label: AppTexts.saleItemQty,
          width: const AppColumnWidth.intrinsic(),
          alignment: Alignment.centerRight,
          cellBuilder: (i) => Text('${i.quantity}', style: AppTextStyles.amountXs),
        ),
        AppTableColumn(
          label: AppTexts.saleItemUnitPrice,
          width: const AppColumnWidth.intrinsic(min: 64),
          alignment: Alignment.centerRight,
          cellBuilder: (i) => Text(Convert.numberToDisplay(i.unitPrice), style: AppTextStyles.amountXs),
        ),
        AppTableColumn(
          label: AppTexts.saleDiscount,
          width: const AppColumnWidth.intrinsic(min: 64),
          alignment: Alignment.centerRight,
          cellBuilder: (i) => Text(
            i.reduction > 0 ? '-${Convert.numberToDisplay(i.reduction)}' : '—',
            style: AppTextStyles.amountXs.copyWith(color: i.reduction > 0 ? AppColors.warning : AppColors.textMuted),
          ),
        ),
        AppTableColumn(
          label: AppTexts.saleItemSubtotal,
          width: const AppColumnWidth.intrinsic(min: 64),
          alignment: Alignment.centerRight,
          cellBuilder: (i) =>
              Text(Convert.numberToDisplay(i.subtotal), style: AppTextStyles.amount.copyWith(color: AppColors.accent)),
        ),
      ],
    );
  }

  Widget _buildPayments() {
    return AppTable<Payment>(
      compact: true,
      rowHeight: 40,
      items: sale.payments!,
      columns: [
        AppTableColumn(
          label: AppTexts.salePayments,
          flex: 1,
          cellBuilder: (p) =>
              Text(DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(p.createdAt), style: AppTextStyles.body),
        ),
        AppTableColumn(
          label: AppTexts.salePaymentMethod,
          width: const AppColumnWidth.intrinsic(),
          alignment: Alignment.centerRight,
          cellBuilder: (p) => Text(_methodLabel(p.paymentMethod), style: AppTextStyles.bodySm),
        ),
        AppTableColumn(
          label: AppTexts.saleTotal,
          width: const AppColumnWidth.intrinsic(min: 64),
          alignment: Alignment.centerRight,
          cellBuilder: (p) =>
              Text(Convert.numberToDisplay(p.amount), style: AppTextStyles.amount.copyWith(color: AppColors.accent)),
        ),
      ],
    );
  }

  static String _methodLabel(PaymentMethod m) => switch (m) {
    PaymentMethod.cash => AppTexts.saleCash,
    PaymentMethod.card => AppTexts.saleCard,
    PaymentMethod.nita => AppTexts.saleNita,
    PaymentMethod.amana => AppTexts.saleAmana,
    PaymentMethod.wave => AppTexts.saleWave,
  };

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
          style: AppTextStyles.captionMedium.copyWith(fontWeight: FontWeight.w600, color: color),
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
          style: AppTextStyles.captionMedium.copyWith(fontWeight: FontWeight.w600, color: color),
        ),
      ),
    );
  }
}

