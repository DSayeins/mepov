part of 'product_screen.dart';

// ─────────────────────────────────────────────
//  LIST HEADER
// ─────────────────────────────────────────────

class _ProductListHeader extends StatelessWidget {
  const _ProductListHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bgElevated,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
      child: Row(
        children: [
          const SizedBox(width: 40 + AppSpacing.md),
          Expanded(
            child: Text(AppTexts.productName, style: AppTextStyles.overline),
          ),
          const SizedBox(width: AppSpacing.md),
          SizedBox(width: 120, child: Text(AppTexts.productPrice, style: AppTextStyles.overline)),
          const SizedBox(width: AppSpacing.md),
          SizedBox(width: 80, child: Text(AppTexts.productQuantity, style: AppTextStyles.overline)),
          const SizedBox(width: 120 + AppSpacing.md),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PRICE CHIP
// ─────────────────────────────────────────────

class _PriceChip extends StatelessWidget {
  const _PriceChip({required this.price});

  final int price;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        Convert.numberToDisplay(price),
        style: AppTextStyles.amountXs,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  STOCK CELL
// ─────────────────────────────────────────────

class _StockCell extends StatelessWidget {
  const _StockCell({required this.quantity, required this.alertThreshold});

  final int quantity;
  final int alertThreshold;

  @override
  Widget build(BuildContext context) {
    // Rupture (stock nul ou négatif) signalée même sans seuil d'alerte.
    final isOut = quantity <= 0;
    final isLow = isOut || (alertThreshold > 0 && quantity <= alertThreshold);
    final isNear = alertThreshold > 0 && !isLow && quantity <= alertThreshold * 2;

    final textColor = isOut
        ? AppColors.danger
        : isLow
        ? AppColors.warning
        : isNear
            ? AppColors.warning.withValues(alpha: 0.8)
            : AppColors.textPrimary;

    final barColor = isLow
        ? AppColors.warning
        : isNear
            ? AppColors.warning.withValues(alpha: 0.6)
            : AppColors.success;

    final double ratio = alertThreshold > 0
        ? (quantity / (alertThreshold * 3)).clamp(0.0, 1.0)
        : 1.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLow) ...[
              Icon(
                Icons.warning_amber_rounded,
                size: 11,
                color: isOut ? AppColors.danger : AppColors.warning,
                semanticLabel: AppTexts.productStatsLowStock,
              ),
              const SizedBox(width: 3),
            ],
            Text(
              '$quantity',
              style: AppTextStyles.label.copyWith(fontWeight: isLow ? FontWeight.w600 : FontWeight.w400, color: textColor),
            ),
          ],
        ),
        if (alertThreshold > 0) ...[
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xs),
            child: SizedBox(
              height: 3,
              child: Stack(
                children: [
                  Container(color: AppColors.bgElevated),
                  FractionallySizedBox(
                    widthFactor: ratio,
                    alignment: Alignment.centerLeft,
                    child: Container(color: barColor),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  DELETE CONFIRM
// ─────────────────────────────────────────────

void _showDeleteConfirm(BuildContext context, Product p) {
  showConfirmDialog(
    context: context,
    title: AppTexts.delete,
    message: AppTexts.productDeleteConfirm,
    confirmLabel: AppTexts.delete,
    isDanger: true,
    onConfirm: () => context.read<ProductBloc>().add(DeleteProductRequested(p.id)),
  );
}
