part of 'product_screen.dart';

// ─────────────────────────────────────────────
//  PRODUCT STATS VIEW
// ─────────────────────────────────────────────

class _ProductStatsView extends StatelessWidget {
  const _ProductStatsView();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProductStatsBloc>(),
      child: const _ProductStatsContent(),
    );
  }
}

class _ProductStatsContent extends StatefulWidget {
  const _ProductStatsContent();

  @override
  State<_ProductStatsContent> createState() => _ProductStatsContentState();
}

class _ProductStatsContentState extends State<_ProductStatsContent> with SectionMemoryMixin {
  // Période des classements de ventes ; « Ce mois-ci » par défaut, comme l'historique des ventes.
  DateFilter get _dateFilter => recall('products.stats.period', const DateFilter.preset(DatePreset.thisMonth));
  set _dateFilter(DateFilter value) => remember('products.stats.period', value);
  ProductSalesSort get _sort => recall('products.stats.sort', ProductSalesSort.quantity);
  set _sort(ProductSalesSort value) => remember('products.stats.sort', value);

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final bounds = _dateFilter.bounds();
    context.read<ProductStatsBloc>().add(LoadProductStatsRequested(from: bounds?.$1, to: bounds?.$2, sort: _sort));
  }

  /// Articles (cartes, alertes de stock) et indicateurs de la période en cours.
  void _refresh() {
    context.read<ProductBloc>().add(const LoadProductsRequested());
    _load();
  }

  void _changeSort(ProductSalesSort sort) {
    if (sort == _sort) return;
    setState(() => _sort = sort);
    _load();
  }

  void _changeDateFilter(DateFilter filter) {
    setState(() => _dateFilter = filter);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      buildWhen: (_, curr) => curr is ProductLoaded || curr is ProductLoading || curr is ProductInitial,
      builder: (context, state) {
        if (state is ProductLoading || state is ProductInitial) {
          return const Center(child: CircularProgressIndicator(semanticsLabel: AppTexts.loading));
        }
        if (state is! ProductLoaded) return const SizedBox.shrink();

        final products   = state.products;
        final stockValue = StockValue.of(products);
        final lowStock   = products.where((p) => p.isLowStock).toList();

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
                    label: AppTexts.productStatsPurchaseValue,
                    value: Convert.numberToDisplay(stockValue.purchase),
                    icon: Icons.shopping_cart_outlined,
                    color: AppColors.accent,
                    subtitle: stockValue.missingPurchasePrice > 0
                        ? AppTexts.productStatsMissingPurchasePrice(stockValue.missingPurchasePrice)
                        : null,
                  )),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: AppStatCard(
                    label: AppTexts.productStatsSaleValue,
                    value: Convert.numberToDisplay(stockValue.sale),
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
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(child: AppDateFilterBar(value: _dateFilter, onChanged: _changeDateFilter)),
                  const SizedBox(width: AppSpacing.md),
                  AppFilterChip(
                    label: AppTexts.productStatsSortQuantity,
                    active: _sort == ProductSalesSort.quantity,
                    onTap: () => _changeSort(ProductSalesSort.quantity),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppFilterChip(
                    label: AppTexts.productStatsSortRevenue,
                    active: _sort == ProductSalesSort.revenue,
                    onTap: () => _changeSort(ProductSalesSort.revenue),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  AppRefreshButton(onTap: _refresh),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: BlocBuilder<ProductStatsBloc, ProductStatsState>(
                  builder: (context, statsState) => switch (statsState) {
                    ProductStatsInitial() || ProductStatsLoading() => const Center(child: CircularProgressIndicator(semanticsLabel: AppTexts.loading)),
                    ProductStatsFailure(:final message) => _StatsFailure(message: message, onRetry: _load),
                    ProductStatsLoaded(:final stats) => _StatsPanels(stats: stats, lowStock: lowStock),
                  },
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
//  STATS PANELS
// ─────────────────────────────────────────────

/// Classements des ventes, puis articles en alerte et peu mouvementés. Les quatre panneaux restent
/// affichés : un panneau vide le dit, la mise en page ne change pas d'une période à l'autre.
class _StatsPanels extends StatelessWidget {
  const _StatsPanels({required this.stats, required this.lowStock});

  final ProductStats stats;
  final List<Product> lowStock;

  @override
  Widget build(BuildContext context) {
    final best = stats.bestSellers;
    final worst = stats.worstSellers;
    final lowMovement = stats.lowMovement;
    return Column(
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: AppStatsPanel<ProductSalesStat>(
                title: AppTexts.productStatsBestSellers,
                icon: Icons.trending_up_rounded,
                color: AppColors.success,
                items: best,
                emptyMessage: AppTexts.productStatsNoSales,
                itemBuilder: (stat) => _SalesStatRow(stat: stat),
              )),
              const SizedBox(width: AppSpacing.lg),
              // Vide seulement sans aucun article : les articles non vendus y figurent à 0.
              Expanded(child: AppStatsPanel<ProductSalesStat>(
                title: AppTexts.productStatsWorstSellers,
                icon: Icons.trending_down_rounded,
                color: AppColors.danger,
                items: worst,
                emptyMessage: AppTexts.productStatsNoProducts,
                itemBuilder: (stat) => _SalesStatRow(stat: stat),
              )),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: AppStatsPanel<Product>(
                title: AppTexts.productStatsLowStockList,
                icon: Icons.warning_amber_rounded,
                color: AppColors.warning,
                items: lowStock,
                emptyMessage: AppTexts.productStatsNoLowStock,
                itemBuilder: (p) => _ProductStatRow(product: p),
              )),
              const SizedBox(width: AppSpacing.lg),
              Expanded(child: AppStatsPanel<Product>(
                title: AppTexts.productStatsLowMovement,
                subtitle: AppTexts.productStatsLowMovementHint(
                  ProductStats.lowMovementMaxMovements,
                  ProductStats.lowMovementDays,
                ),
                icon: Icons.trending_down_rounded,
                color: AppColors.textMuted,
                items: lowMovement,
                emptyMessage: AppTexts.productStatsNoLowMovement,
                itemBuilder: (p) => _ProductStatRow(product: p),
              )),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  STATS FAILURE
// ─────────────────────────────────────────────

/// Échec du chargement des indicateurs : message et nouvel essai.
class _StatsFailure extends StatelessWidget {
  const _StatsFailure({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: onRetry,
            child: const Text(AppTexts.retry),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  SALES STAT ROW
// ─────────────────────────────────────────────

class _SalesStatRow extends StatelessWidget {
  const _SalesStatRow({required this.stat});

  final ProductSalesStat stat;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(stat.productName, style: AppTextStyles.body, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            AppTexts.productStatsUnits(stat.quantitySold),
            style: AppTextStyles.bodySm.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(Convert.numberToDisplay(stat.revenue), style: AppTextStyles.amount),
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
            AppTexts.productStatsUnits(product.quantity),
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
