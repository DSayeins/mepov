part of 'product_screen.dart';

// ─────────────────────────────────────────────
//  PRICE CHIP
// ─────────────────────────────────────────────

class _PriceChip extends StatelessWidget {
  const _PriceChip({required this.price});

  final int price;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.bgElevated,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          Convert.numberToDisplay(price),
          style: AppTextStyles.amountXs,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  STOCK CELL
// ─────────────────────────────────────────────

class _StockCell extends StatelessWidget {
  const _StockCell({required this.quantity, required this.isLowStock});

  final int quantity;
  final bool isLowStock;

  @override
  Widget build(BuildContext context) {
    if (!isLowStock) return Text('$quantity', style: AppTextStyles.body);

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
        decoration: BoxDecoration(color: AppColors.warningSoft, borderRadius: BorderRadius.circular(AppRadius.sm)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning_amber_rounded, size: 11, color: AppColors.warning),
            const SizedBox(width: 4),
            Text(
              '$quantity',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.warning),
            ),
          ],
        ),
      ),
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
