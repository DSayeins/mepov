import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/themes/app_theme.dart';

// ─────────────────────────────────────────────
//  LAST SALE SECTION
// ─────────────────────────────────────────────

class LastSaleSection extends StatelessWidget {
  const LastSaleSection({super.key, required this.sales, required this.isLoading});

  final List<Sale> sales;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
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
                const Icon(FontAwesomeIcons.clockRotateLeft, color: AppColors.accent, size: 14),
                const AppHGap(size: AppSpacing.sm),
                Text('Dernières ventes', style: AppTextStyles.bodyStrong),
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
                : sales.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(FontAwesomeIcons.cartShopping, color: AppColors.textMuted, size: 28),
                        const AppGap(size: AppSpacing.sm),
                        Text("Aucune vente aujourd'hui", style: AppTextStyles.body),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    itemCount: sales.length,
                    separatorBuilder: (_, _) => const Divider(color: AppColors.border, height: 1),
                    itemBuilder: (_, i) => _SaleItem(sale: sales[i]),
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

class _SaleItem extends StatelessWidget {
  const _SaleItem({required this.sale});

  final Sale sale;

  IconData get _icon => switch (sale.type.toLowerCase()) {
    'crédit' => FontAwesomeIcons.creditCard,
    'remboursement' => FontAwesomeIcons.arrowRotateLeft,
    _ => FontAwesomeIcons.cartShopping,
  };

  Color get _color => switch (sale.type.toLowerCase()) {
    'crédit' => AppColors.warning,
    'remboursement' => AppColors.danger,
    _ => AppColors.accent,
  };

  @override
  Widget build(BuildContext context) {
    final bgColor = _color.withValues(alpha: 0.15);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        children: [
          // Icône type
          DecoratedBox(
            decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(AppRadius.sm)),
            child: SizedBox(
              width: 32,
              height: 32,
              child: Center(child: Icon(_icon, size: 12, color: _color)),
            ),
          ),
          const AppHGap(size: AppSpacing.sm),

          // Infos
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sale.type,
                  style: AppTextStyles.bodyStrong.copyWith(fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(Convert.dateToString(sale.date), style: AppTextStyles.bodySmall),
              ],
            ),
          ),

          // Montant
          Text(Convert.intToCurrency(sale.net), style: AppTextStyles.amount),
        ],
      ),
    );
  }
}
