part of 'sale_screen.dart';

// ─────────────────────────────────────────────
//  SALE DETAIL PANEL
// ─────────────────────────────────────────────

class _SaleDetailPanel extends StatelessWidget {
  const _SaleDetailPanel({required this.sale, required this.onClose});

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
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Text(Convert.numberToDisplay(sale.total), style: AppTextStyles.amount),
                    const SizedBox(width: AppSpacing.sm),
                    _TypeBadge(type: sale.type),
                    const SizedBox(width: AppSpacing.xs),
                    _StatusBadge(status: sale.status),
                  ],
                ),
                if (sale.client != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(sale.client!.name, style: AppTextStyles.bodyMedium),
                  if (sale.client!.phone != null)
                    Text(sale.client!.phone!, style: AppTextStyles.bodySm),
                ],
              ],
            ),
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
