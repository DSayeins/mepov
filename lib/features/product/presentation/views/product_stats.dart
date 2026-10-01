part of 'product_screen.dart';

// ─────────────────────────────────────────────
//  PRODUCT STATS VIEW
// ─────────────────────────────────────────────

class _ProductStatsView extends StatefulWidget {
  const _ProductStatsView();

  @override
  State<_ProductStatsView> createState() => _ProductStatsViewState();
}

class _ProductStatsViewState extends State<_ProductStatsView> {
  List<Product>? _lowMovement;
  List<Map<String, dynamic>>? _bestSellers;
  List<Map<String, dynamic>>? _worstSellers;

  @override
  void initState() {
    super.initState();
    sl<GetLowMovementProducts>()().then((result) {
      result.fold((_) {}, (products) {
        if (mounted) setState(() => _lowMovement = products);
      });
    });
    sl<GetBestSellers>()().then((result) {
      result.fold((_) {}, (rows) {
        if (mounted) setState(() => _bestSellers = rows);
      });
    });
    sl<GetWorstSellers>()().then((result) {
      result.fold((_) {}, (rows) {
        if (mounted) setState(() => _worstSellers = rows);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      buildWhen: (_, curr) => curr is ProductLoaded || curr is ProductLoading || curr is ProductInitial,
      builder: (context, state) {
        if (state is ProductLoading || state is ProductInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is! ProductLoaded) return const SizedBox.shrink();

        final products   = state.products;
        final totalValue = products.fold(0.0, (s, p) => s + p.price * p.quantity);
        final lowStock   = products.where((p) => p.isLowStock).toList();
        final avgPrice   = products.isEmpty ? 0.0 : products.fold(0.0, (s, p) => s + p.price) / products.length;

        return Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: AppStatCard(
                    label: AppTexts.productStatsTotal,
                    value: '${products.length}',
                    icon: Icons.inventory_2_outlined,
                    color: AppColors.accent,
                  )),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: AppStatCard(
                    label: AppTexts.productStatsValue,
                    value: Convert.numberToDisplay(totalValue.toInt()),
                    icon: Icons.account_balance_wallet_outlined,
                    color: AppColors.success,
                  )),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: AppStatCard(
                    label: AppTexts.productStatsLowStock,
                    value: '${lowStock.length}',
                    icon: Icons.warning_amber_rounded,
                    color: AppColors.warning,
                  )),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: AppStatCard(
                    label: AppTexts.productStatsAvgPrice,
                    value: Convert.numberToDisplay(avgPrice.toInt()),
                    icon: Icons.tag_rounded,
                    color: AppColors.textSecondary,
                  )),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_bestSellers?.isNotEmpty ?? false)
                            Expanded(child: AppStatsPanel<Map<String, dynamic>>(
                              title: AppTexts.productStatsBestSellers,
                              icon: Icons.trending_up_rounded,
                              color: AppColors.success,
                              items: _bestSellers!,
                              itemBuilder: (row) => _SalesStatRow(row: row),
                            )),
                          if ((_bestSellers?.isNotEmpty ?? false) && (_worstSellers?.isNotEmpty ?? false))
                            const SizedBox(width: AppSpacing.lg),
                          if (_worstSellers?.isNotEmpty ?? false)
                            Expanded(child: AppStatsPanel<Map<String, dynamic>>(
                              title: AppTexts.productStatsWorstSellers,
                              icon: Icons.trending_down_rounded,
                              color: AppColors.danger,
                              items: _worstSellers!,
                              itemBuilder: (row) => _SalesStatRow(row: row),
                            )),
                        ],
                      ),
                    ),
                    if (lowStock.isNotEmpty || (_lowMovement?.isNotEmpty ?? false)) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (lowStock.isNotEmpty)
                              Expanded(child: AppStatsPanel<Product>(
                                title: AppTexts.productStatsLowStockList,
                                icon: Icons.warning_amber_rounded,
                                color: AppColors.warning,
                                items: lowStock,
                                itemBuilder: (p) => _ProductStatRow(product: p),
                              )),
                            if (lowStock.isNotEmpty && (_lowMovement?.isNotEmpty ?? false))
                              const SizedBox(width: AppSpacing.lg),
                            if (_lowMovement?.isNotEmpty ?? false)
                              Expanded(child: AppStatsPanel<Product>(
                                title: AppTexts.productStatsLowMovement,
                                icon: Icons.trending_down_rounded,
                                color: AppColors.textMuted,
                                items: _lowMovement!,
                                itemBuilder: (p) => _ProductStatRow(product: p),
                              )),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  SALES STAT ROW
// ─────────────────────────────────────────────

class _SalesStatRow extends StatelessWidget {
  const _SalesStatRow({required this.row});

  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) {
    final name = row['product_name'] as String? ?? '';
    final qty = switch (row['quantity_sold']) {
      int v => v,
      String v => int.tryParse(v) ?? 0,
      _ => 0,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(name, style: AppTextStyles.body, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            '$qty unité${qty > 1 ? "s" : ""}',
            style: AppTextStyles.amountXs,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PRODUCT STAT ROW
// ─────────────────────────────────────────────

class _ProductStatRow extends StatelessWidget {
  const _ProductStatRow({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(product.name, style: AppTextStyles.body, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            '${product.quantity} unité${product.quantity > 1 ? "s" : ""}',
            style: AppTextStyles.bodySm.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            Convert.numberToDisplay(product.price.toInt()),
            style: AppTextStyles.amount.copyWith(fontSize: 13),
          ),
        ],
      ),
    );
  }
}
