part of 'product_screen.dart';

// ─────────────────────────────────────────────
//  PRODUCT CONTENT
// ─────────────────────────────────────────────

class _ProductContent extends StatefulWidget {
  const _ProductContent({
    required this.searchQuery,
    required this.lowStockOnly,
    required this.onProductsUpdated,
  });

  final String searchQuery;
  final bool lowStockOnly;
  final ValueChanged<List<Product>> onProductsUpdated;

  @override
  State<_ProductContent> createState() => _ProductContentState();
}

class _ProductContentState extends State<_ProductContent> {
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    final state = context.read<ProductBloc>().state;
    if (state is ProductLoaded) {
      _products = state.products;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onProductsUpdated(state.products);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductBloc, ProductState>(
      listenWhen: (_, current) => current is ProductLoaded || current is ProductExported,
      listener: (context, state) {
        if (state is ProductLoaded) {
          setState(() => _products = state.products);
          widget.onProductsUpdated(state.products);
        }
      },
      buildWhen: (_, current) => current is! ProductExporting && current is! ProductExported,
      builder: (context, state) {
        final isLoading = state is ProductLoading || state is ProductInitial || state is ProductProcessing;

        if (isLoading) return const Center(child: CircularProgressIndicator(semanticsLabel: AppTexts.loading));

        // Échec sans liste chargée : message et relance ; sinon la liste reste (snackbar de l'écran).
        if (state is ProductFailure && _products.isEmpty) {
          return AppErrorState(
            message: state.message,
            onRetry: () => context.read<ProductBloc>().add(const LoadProductsRequested()),
          );
        }

        var items = widget.searchQuery.isEmpty
            ? _products
            : _products.where((p) => p.name.toLowerCase().contains(widget.searchQuery.toLowerCase())).toList();
        if (widget.lowStockOnly) items = items.where((p) => p.isLowStock).toList();

        if (items.isEmpty) {
          final noResults = widget.searchQuery.isNotEmpty && _products.isNotEmpty;
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.bgElevated,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    noResults ? Icons.search_off_rounded : Icons.inventory_2_outlined,
                    size: 24,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  noResults ? AppTexts.noData : AppTexts.productEmptyTitle,
                  style: AppTextStyles.h3,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  noResults
                      ? '"${widget.searchQuery}" — aucun résultat'
                      : AppTexts.productEmptySubtitle,
                  style: AppTextStyles.bodySm,
                ),
                if (!noResults) ...[
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton.icon(
                    onPressed: () => _ProductFormDialog.show(context),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text(AppTexts.add),
                  ),
                ],
              ],
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Column(
              children: [
                const _ProductListHeader(),
                const Divider(height: 1, color: AppColors.border),
                Expanded(
                  child: ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (context, i) => const Divider(height: 1, color: AppColors.border),
                    itemBuilder: (_, i) => _ProductCard(product: items[i]),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  PRODUCT CARD
// ─────────────────────────────────────────────

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final iconColor = p.isLowStock ? AppColors.warning : AppColors.accent;

    // Pas d'action sur la ligne entière : curseur normal ; actions visibles au survol ou au focus.
    return AppListTile.builder(
      builder: (context, highlighted) => Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(
                p.isLowStock ? Icons.warning_amber_rounded : Icons.inventory_2_outlined,
                size: 18,
                color: iconColor,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: AppTextStyles.bodyMedium, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(
                    p.description ?? '—',
                    style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            SizedBox(width: 120, child: _PriceChip(price: p.price)),
            const SizedBox(width: AppSpacing.md),
            SizedBox(width: 80, child: _StockCell(quantity: p.quantity, alertThreshold: p.alertThreshold)),
            // Toujours dans l'arbre (atteignables par Tab), visibles seulement quand la ligne est en évidence.
            SizedBox(
              width: 120,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 140),
                opacity: highlighted ? 1 : 0,
                child: _buildActions(context, p),
              ),
            ),
          ],
        ),
    );
  }

  Widget _buildActions(BuildContext context, Product p) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: () => context.push(AppRoutes.productMovementsOf(p.id)),
          icon: const Icon(Icons.swap_vert_rounded, size: 16),
          color: AppColors.textSecondary,
          tooltip: AppTexts.movementTitle,
        ),
        IconButton(
          onPressed: () => _ProductFormDialog.show(context, product: p),
          icon: const Icon(Icons.edit_outlined, size: 16),
          color: AppColors.textSecondary,
          tooltip: AppTexts.edit,
        ),
        if (sl<UserService>().isAdmin)
          IconButton(
            onPressed: () => _showDeleteConfirm(context, p),
            icon: const Icon(Icons.delete_outline_rounded, size: 16),
            color: AppColors.danger,
            tooltip: AppTexts.delete,
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  FILTER CHIP
// ─────────────────────────────────────────────

class _ProductFilterChip extends StatelessWidget {
  const _ProductFilterChip({
    required this.label,
    required this.count,
    required this.active,
    required this.color,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      // Lecteur d'écran : case cochée ou non.
      container: true,
      checked: active,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
            decoration: BoxDecoration(
              color: active ? color.withValues(alpha: 0.12) : AppColors.bgElevated,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: active ? color.withValues(alpha: 0.5) : AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.warning_amber_rounded, size: 13, color: active ? color : AppColors.textMuted),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  label,
                  style: AppTextStyles.captionMedium.copyWith(fontWeight: FontWeight.w600, color: active ? color : AppColors.textMuted),
                ),
                const SizedBox(width: AppSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
                  decoration: BoxDecoration(
                    color: active ? color.withValues(alpha: 0.15) : AppColors.bgSurface,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(color: active ? color.withValues(alpha: 0.3) : AppColors.border),
                  ),
                  child: Text(
                    '$count',
                    style: AppTextStyles.captionMedium.copyWith(fontWeight: FontWeight.w700, color: active ? color : AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
