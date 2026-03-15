import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/themes/app_theme.dart';

// ─────────────────────────────────────────────
//  STOCK ALERT SECTION
// ─────────────────────────────────────────────

class StockAlertSection extends StatelessWidget {
  const StockAlertSection({
    super.key,
    required this.outOfStock,
    required this.nearThreshold,
    required this.isLoading,
  });

  final List<Product> outOfStock;

  /// Produits proches du seuil d'alerte (pas encore en rupture).
  final List<Product> nearThreshold;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final combined = [
      ...outOfStock.map((p) => (p, true)),
      ...nearThreshold.map((p) => (p, false)),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                const Icon(FontAwesomeIcons.triangleExclamation, color: AppColors.danger, size: 14),
                const AppHGap(size: AppSpacing.sm),
                Text('Alertes stock', style: AppTextStyles.bodyStrong),
                const Spacer(),
                if (outOfStock.isNotEmpty)
                  _AlertBadge(count: outOfStock.length, color: AppColors.danger, bg: AppColors.dangerSoft),
                if (outOfStock.isNotEmpty && nearThreshold.isNotEmpty)
                  const AppHGap(size: AppSpacing.xs),
                if (nearThreshold.isNotEmpty)
                  _AlertBadge(
                    count: nearThreshold.length,
                    color: AppColors.warning,
                    bg: AppColors.warning.withValues(alpha: 0.15),
                  ),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),

          // Corps
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(AppColors.accent),
                    ),
                  )
                : combined.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(FontAwesomeIcons.circleCheck, color: AppColors.success, size: 28),
                        const AppGap(size: AppSpacing.sm),
                        Text('Tous les stocks sont OK', style: AppTextStyles.body),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    itemCount: combined.length,
                    separatorBuilder: (_, _) => const Divider(color: AppColors.border, height: 1),
                    itemBuilder: (_, i) => _StockItem(product: combined[i].$1, isOutOfStock: combined[i].$2),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PRIVATE WIDGETS
// ─────────────────────────────────────────────

class _AlertBadge extends StatelessWidget {
  const _AlertBadge({required this.count, required this.color, required this.bg});

  final int count;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.full)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
        child: Text('$count', style: AppTextStyles.badge.copyWith(color: color)),
      ),
    );
  }
}

class _StockItem extends StatelessWidget {
  const _StockItem({required this.product, required this.isOutOfStock});

  final Product product;
  final bool isOutOfStock;

  @override
  Widget build(BuildContext context) {
    final badgeColor = isOutOfStock ? AppColors.danger : AppColors.warning;
    final badgeBg = isOutOfStock ? AppColors.dangerSoft : AppColors.warning.withValues(alpha: 0.15);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: AppTextStyles.bodyStrong.copyWith(fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text('Seuil : ${product.alert}', style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(AppRadius.full)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
              child: Text('${product.quantity}', style: AppTextStyles.badge.copyWith(color: badgeColor)),
            ),
          ),
        ],
      ),
    );
  }
}
