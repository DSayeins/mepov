part of 'product_screen.dart';

// ─────────────────────────────────────────────
//  COLONNES — initialisées une seule fois
// ─────────────────────────────────────────────

final _productColumns = <AppTableColumn<Product>>[
  AppTableColumn(
    label: AppTexts.productName,
    flex: 4,
    cellBuilder: (p) => Text(p.name, style: AppTextStyles.bodyMedium, overflow: TextOverflow.ellipsis),
  ),
  AppTableColumn(
    label: AppTexts.productPrice,
    flex: 2,
    cellBuilder: (p) => _PriceChip(price: p.price),
  ),
  AppTableColumn(
    label: AppTexts.productQuantity,
    flex: 2,
    cellBuilder: (p) => _StockCell(quantity: p.quantity, isLowStock: p.isLowStock),
  ),
  AppTableColumn(
    label: AppTexts.productAlert,
    flex: 1,
    cellBuilder: (p) => Text('${p.alertThreshold}', style: AppTextStyles.body),
  ),
  AppTableColumn(
    label: AppTexts.productBarcode,
    flex: 3,
    cellBuilder: (p) => Text(
      p.barcode ?? '—',
      style: TextStyle(
        fontFamily: p.barcode != null ? 'JetBrainsMono' : null,
        fontSize: 12,
        letterSpacing: p.barcode != null ? 0.5 : 0,
        color: p.barcode != null ? AppColors.textSecondary : AppColors.textMuted,
      ),
      overflow: TextOverflow.ellipsis,
    ),
  ),
];

// ─────────────────────────────────────────────
//  PRODUCT CONTENT
// ─────────────────────────────────────────────

class _ProductContent extends StatefulWidget {
  const _ProductContent({required this.searchQuery, required this.onProductsUpdated});

  final String searchQuery;
  final ValueChanged<List<Product>> onProductsUpdated;

  @override
  State<_ProductContent> createState() => _ProductContentState();
}

class _ProductContentState extends State<_ProductContent> {
  List<Product> _products = [];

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
      buildWhen: (previous, current) => current is! ProductExporting && current is! ProductExported,
      builder: (context, state) {
        final isLoading = state is ProductLoading || state is ProductInitial || state is ProductProcessing;

        final items = widget.searchQuery.isEmpty
            ? _products
            : _products.where((p) => p.name.toLowerCase().contains(widget.searchQuery.toLowerCase())).toList();

        final noSearchResults = widget.searchQuery.isNotEmpty && items.isEmpty && _products.isNotEmpty;

        final ({IconData icon, String title, String subtitle, Widget? action}) empty = switch (noSearchResults) {
          true => (
            icon: Icons.search_off_rounded,
            title: AppTexts.noData,
            subtitle: '"${widget.searchQuery}" — aucun résultat',
            action: null,
          ),
          false => (
            icon: Icons.inventory_2_outlined,
            title: AppTexts.productEmptyTitle,
            subtitle: AppTexts.productEmptySubtitle,
            action: FilledButton.icon(
              onPressed: () => _ProductFormDialog.show(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text(AppTexts.add),
            ) as Widget?,
          ),
        };

        return AppTable<Product>(
          columns: _productColumns,
          items: items,
          isLoading: isLoading,
          emptyIcon: empty.icon,
          emptyTitle: empty.title,
          emptySubtitle: empty.subtitle,
          emptyAction: empty.action,
          actionsWidth: 104,
          actionsBuilder: (p) => [
            AppTableAction(
              icon: Icons.swap_vert_rounded,
              hoverColor: AppColors.emerald,
              tooltip: AppTexts.movementTitle,
              onTap: () => context.push(AppRoutes.productMovementsOf(p.id)),
            ),
            const SizedBox(width: AppSpacing.xs),
            AppTableAction(
              icon: Icons.edit_outlined,
              hoverColor: AppColors.accent,
              tooltip: AppTexts.edit,
              onTap: () => _ProductFormDialog.show(context, product: p),
            ),
            if (sl<UserService>().isAdmin) ...[
              const SizedBox(width: AppSpacing.xs),
              AppTableAction(
                icon: Icons.delete_outline_rounded,
                hoverColor: AppColors.danger,
                tooltip: AppTexts.delete,
                onTap: () => _showDeleteConfirm(context, p),
              ),
            ],
          ],
        );
      },
    );
  }
}
