import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/category.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/movement/view/movement_screen.dart';
import 'package:mepov/features/products/view/bloc/category_bloc.dart';
import 'package:mepov/features/products/view/bloc/product_bloc.dart';
import 'package:mepov/features/products/view/components/category_manage_dialog.dart';
import 'package:mepov/features/products/view/components/product_create_form.dart';
import 'package:mepov/features/products/view/components/product_edit_form.dart';
import 'package:mepov/features/products/view/components/product_list_item.dart';
import 'package:mepov/features/products/view/components/product_search_form.dart';

// ─────────────────────────────────────────────
//  PRODUCT SCREEN
// ─────────────────────────────────────────────

const _kLowStockMargin = 10;

enum _StockFilter { all, inStock, lowStock, outOfStock }

enum _SortOption { nameAZ, nameZA, stockAsc, stockDesc, priceAsc, priceDesc }

extension _SortOptionLabel on _SortOption {
  String get label => switch (this) {
    _SortOption.nameAZ => 'Nom A → Z',
    _SortOption.nameZA => 'Nom Z → A',
    _SortOption.stockAsc => 'Stock croissant',
    _SortOption.stockDesc => 'Stock décroissant',
    _SortOption.priceAsc => 'Prix croissant',
    _SortOption.priceDesc => 'Prix décroissant',
  };

  IconData get icon => switch (this) {
    _SortOption.nameAZ || _SortOption.nameZA => FontAwesomeIcons.arrowDownAZ,
    _SortOption.stockAsc || _SortOption.stockDesc => FontAwesomeIcons.boxOpen,
    _SortOption.priceAsc || _SortOption.priceDesc => FontAwesomeIcons.tag,
  };
}

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, this.user});

  final User? user;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> with NotificationMixin<ProductScreen> {
  final _searchController = TextEditingController();
  _StockFilter _activeFilter = _StockFilter.all;
  _SortOption _sortOption = _SortOption.nameAZ;
  int? _selectedCategoryId; // null = toutes les catégories

  User? get _user => widget.user;

  @override
  void initState() {
    super.initState();
    context.read<ProductBloc>().add(const ProductInit());
    context.read<CategoryBloc>().add(const CategoryInit());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> _applyFilter(List<Product> products) => switch (_activeFilter) {
    _StockFilter.all => products,
    _StockFilter.inStock => products.where((p) => p.quantity > p.alert + _kLowStockMargin).toList(),
    _StockFilter.lowStock =>
      products.where((p) => p.quantity > p.alert && p.quantity <= p.alert + _kLowStockMargin).toList(),
    _StockFilter.outOfStock => products.where((p) => p.quantity <= p.alert).toList(),
  };

  List<Product> _applySort(List<Product> products) {
    final list = List<Product>.from(products);
    switch (_sortOption) {
      case _SortOption.nameAZ:
        list.sort((a, b) => a.name.compareTo(b.name));
      case _SortOption.nameZA:
        list.sort((a, b) => b.name.compareTo(a.name));
      case _SortOption.stockAsc:
        list.sort((a, b) => a.quantity.compareTo(b.quantity));
      case _SortOption.stockDesc:
        list.sort((a, b) => b.quantity.compareTo(a.quantity));
      case _SortOption.priceAsc:
        list.sort((a, b) => a.price.compareTo(b.price));
      case _SortOption.priceDesc:
        list.sort((a, b) => b.price.compareTo(a.price));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductBloc, ProductState>(
      listener: (context, state) {
        if (state is ProductError) showError(state.message);
        if (state is ProductCreated) showSuccess('Produit ajouté avec succès');
        if (state is ProductUpdated) showSuccess('Produit modifié avec succès');
        if (state is ProductDeleted) showSuccess('Produit supprimé avec succès');
        if (state is ProductExported) showSuccess('Export réussi');
      },
      child: BlocBuilder<ProductBloc, ProductState>(
        buildWhen: (_, current) =>
            current is ProductLoading ||
            current is ProductLoaded ||
            current is ProductExporting ||
            current is ProductError,
        builder: (context, state) {
          final products = state is ProductLoaded ? state.products : <Product>[];
          final isLoading = state is ProductLoading;
          final isExporting = state is ProductExporting;
          final isSearching = _searchController.text.isNotEmpty;

          final displayed = _applySort(_applyFilter(products));
          final isFiltered = _activeFilter != _StockFilter.all || isSearching;

          return BaseScreenLayout(
            header: ScreenHeader(
              title: AppTexts.productTitle,
              subtitle: _buildSubtitle(products, displayed, isFiltered),
              icon: FontAwesomeIcons.boxOpen,
              actions: [
                _buildCategoriesButton(),
                const AppHGap(size: AppSpacing.sm),
                _buildAddButton(),
                const AppHGap(size: AppSpacing.sm),
                _buildSortButton(),
                const AppHGap(size: AppSpacing.sm),
                _buildExportButton(products, isExporting),
                const AppHGap(size: AppSpacing.sm),
                _buildRefreshButton(),
              ],
            ),
            body: Column(
              children: [
                // ── Filtres KPI ──
                if (!isLoading && products.isNotEmpty) ...[
                  const AppGap(size: AppSpacing.md),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    child: _StatsRow(
                      products: products,
                      activeFilter: _activeFilter,
                      onFilterChanged: (f) => setState(() => _activeFilter = f),
                    ),
                  ),
                ],

                // ── Filtre catégorie ──
                BlocBuilder<CategoryBloc, CategoryState>(
                  builder: (context, catState) {
                    final categories = catState is CategoryLoaded ? catState.categories : <Category>[];
                    if (categories.isEmpty) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                      child: _CategoryChipsRow(
                        categories: categories,
                        selectedId: _selectedCategoryId,
                        onSelected: (id) {
                          setState(() => _selectedCategoryId = id);
                          context.read<ProductBloc>().add(ProductFilterByCategory(id));
                        },
                      ),
                    );
                  },
                ),

                // ── Recherche ──
                const AppGap(size: AppSpacing.md),
                ProductSearchForm(controller: _searchController, onChanged: (_) => setState(() {})),
                const AppGap(size: AppSpacing.md),

                // ── Liste ──
                Expanded(
                  child: ContentSwitcher<Product>(
                    data: displayed,
                    isLoading: isLoading || isExporting,
                    error: state is ProductError ? state.message : null,
                    emptyIcon: isFiltered ? FontAwesomeIcons.magnifyingGlass : FontAwesomeIcons.boxOpen,
                    emptyMessage: isFiltered ? 'Aucun résultat' : AppTexts.noData,
                    emptySubtitle: isSearching
                        ? 'Aucun produit ne correspond à votre recherche'
                        : isFiltered
                        ? 'Aucun produit dans cette catégorie'
                        : 'Ajoutez votre premier produit pour commencer',
                    onRetry: () => context.read<ProductBloc>().add(const ProductRefresh()),
                    onBuildSuccess: (items) => _buildTable(items),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Subtitle ──────────────────────────────────

  Widget _buildSubtitle(List<Product> all, List<Product> displayed, bool isFiltered) {
    if (isFiltered && displayed.length != all.length) {
      return Text('${displayed.length} / ${all.length} produits', style: AppTextStyles.body);
    }
    final count = all.length;
    return Text('$count produit${count > 1 ? 's' : ''}', style: AppTextStyles.body);
  }

  // ── Bouton Catégories ─────────────────────────

  Widget _buildCategoriesButton() {
    return ActionButton(
      label: 'Catégories',
      icon: FontAwesomeIcons.tag,
      variant: ActionButtonVariant.outlined,
      size: ActionButtonSize.small,
      onPressed: () => showDialog(
        context: context,
        builder: (_) => BlocProvider.value(
          value: context.read<CategoryBloc>(),
          child: const CategoryManageDialog(),
        ),
      ),
    );
  }

  // ── Bouton Ajouter ────────────────────────────

  Widget _buildAddButton() {
    return ActionButton(
      label: 'Ajouter',
      icon: FontAwesomeIcons.plus,
      variant: ActionButtonVariant.primary,
      size: ActionButtonSize.small,
      onPressed: () => showDialog(context: context, builder: (_) => const ProductCreateForm()),
    );
  }

  // ── Bouton Tri ────────────────────────────────

  Widget _buildSortButton() {
    return MenuAnchor(
      menuChildren: _SortOption.values
          .map(
            (opt) => MenuItemButton(
              leadingIcon: Icon(opt.icon, size: 13),
              trailingIcon: _sortOption == opt
                  ? const Icon(FontAwesomeIcons.check, size: 11, color: AppColors.accent)
                  : null,
              onPressed: () => setState(() => _sortOption = opt),
              child: Text(opt.label),
            ),
          )
          .toList(),
      builder: (context, controller, _) => ActionButton(
        label: 'Trier',
        icon: FontAwesomeIcons.arrowDownWideShort,
        variant: ActionButtonVariant.outlined,
        size: ActionButtonSize.small,
        onPressed: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }

  // ── Bouton Export ─────────────────────────────

  Widget _buildExportButton(List<Product> products, bool isExporting) {
    final hasData = products.isNotEmpty;
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          leadingIcon: const Icon(FontAwesomeIcons.list, size: 14),
          onPressed: hasData && !isExporting ? () => context.read<ProductBloc>().add(ProductExport(products)) : null,
          child: const Text('Exporter la liste'),
        ),
      ],
      builder: (context, controller, _) => ActionButton(
        label: isExporting ? 'Export...' : 'Exporter',
        icon: FontAwesomeIcons.fileExcel,
        variant: ActionButtonVariant.outlined,
        size: ActionButtonSize.small,
        isLoading: isExporting,
        onPressed: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }

  // ── Bouton Refresh ────────────────────────────

  Widget _buildRefreshButton() {
    return IconButton(
      onPressed: () => context.read<ProductBloc>().add(const ProductRefresh()),
      icon: const Icon(FontAwesomeIcons.arrowsRotate, size: 14),
      tooltip: 'Actualiser',
      style: IconButton.styleFrom(
        backgroundColor: AppColors.bgElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      ),
    );
  }

  // ── Table ─────────────────────────────────────

  Widget _buildTable(List<Product> products) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
      itemCount: products.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductListItem(
          product: product,
          index: index,
          user: _user,
          onEdit: () => showDialog(
            context: context,
            builder: (_) => ProductEditForm(product: product),
          ),
          onDelete: () => showDialog(
            context: context,
            builder: (_) => _DeleteDialog(
              productName: product.name,
              onConfirm: () => context.read<ProductBloc>().add(ProductDelete(product.id)),
            ),
          ),
          onShowHistory: () => showDialog(
            context: context,
            builder: (_) => MovementScreen(product: product),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  CATEGORY CHIPS ROW
// ─────────────────────────────────────────────

class _CategoryChipsRow extends StatelessWidget {
  const _CategoryChipsRow({
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  final List<Category> categories;
  final int? selectedId;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildChip(
            label: 'Tout',
            color: AppColors.accent,
            isSelected: selectedId == null,
            onTap: () => onSelected(null),
          ),
          const SizedBox(width: AppSpacing.xs),
          ...categories.map(
            (cat) => Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: _buildChip(
                label: cat.name,
                color: cat.color,
                isSelected: selectedId == cat.id,
                onTap: () => onSelected(cat.id),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : AppColors.bgElevated,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: isSelected ? color.withValues(alpha: 0.6) : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? color : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  STATS ROW (filtres)
// ─────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.products, required this.activeFilter, required this.onFilterChanged});

  final List<Product> products;
  final _StockFilter activeFilter;
  final ValueChanged<_StockFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final inStock = products.where((p) => p.quantity > p.alert + _kLowStockMargin).length;
    final lowStock = products.where((p) => p.quantity > p.alert && p.quantity <= p.alert + _kLowStockMargin).length;
    final outOfStock = products.where((p) => p.quantity <= p.alert).length;

    return Row(
      children: [
        _StatCard(
          label: 'Total produits',
          value: '${products.length}',
          icon: FontAwesomeIcons.boxOpen,
          color: AppColors.accent,
          isActive: activeFilter == _StockFilter.all,
          onTap: () => onFilterChanged(_StockFilter.all),
        ),
        const AppHGap(size: AppSpacing.md),
        _StatCard(
          label: 'En stock',
          value: '$inStock',
          icon: FontAwesomeIcons.circleCheck,
          color: AppColors.success,
          isActive: activeFilter == _StockFilter.inStock,
          onTap: () => onFilterChanged(_StockFilter.inStock),
        ),
        const AppHGap(size: AppSpacing.md),
        _StatCard(
          label: 'Stock faible',
          value: '$lowStock',
          icon: FontAwesomeIcons.circleExclamation,
          color: AppColors.warning,
          isActive: activeFilter == _StockFilter.lowStock,
          onTap: () => onFilterChanged(_StockFilter.lowStock),
        ),
        const AppHGap(size: AppSpacing.md),
        _StatCard(
          label: 'Rupture de stock',
          value: '$outOfStock',
          icon: FontAwesomeIcons.triangleExclamation,
          color: AppColors.danger,
          isActive: activeFilter == _StockFilter.outOfStock,
          onTap: () => onFilterChanged(_StockFilter.outOfStock),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  STAT CARD
// ─────────────────────────────────────────────

class _StatCard extends StatefulWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isActive;
  final VoidCallback onTap;

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.isActive;
    final color = widget.color;

    return Expanded(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: active
                  ? color.withValues(alpha: 0.14)
                  : _hovered
                  ? color.withValues(alpha: 0.10)
                  : color.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: active
                    ? color.withValues(alpha: 0.5)
                    : _hovered
                    ? color.withValues(alpha: 0.35)
                    : color.withValues(alpha: 0.2),
                width: active ? 1.5 : 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
              child: Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: active ? 0.2 : 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: SizedBox(
                      width: 38,
                      height: 38,
                      child: Center(child: Icon(widget.icon, size: 16, color: color)),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.value,
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: color,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(widget.label, style: AppTextStyles.label.copyWith(fontSize: 10)),
                      ],
                    ),
                  ),
                  if (active) Icon(FontAwesomeIcons.check, size: 11, color: color.withValues(alpha: 0.7)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  DELETE DIALOG
// ─────────────────────────────────────────────

class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog({required this.productName, required this.onConfirm});

  final String productName;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.border),
      ),
      title: Row(
        children: [
          const Icon(FontAwesomeIcons.triangleExclamation, color: AppColors.danger, size: 18),
          const AppHGap(size: AppSpacing.sm),
          Text('Supprimer le produit', style: AppTextStyles.bodyStrong),
        ],
      ),
      content: Text('Voulez-vous supprimer l\'article "$productName" ?', style: AppTextStyles.body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Annuler', style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(context);
            onConfirm();
          },
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          child: const Text('Supprimer'),
        ),
      ],
    );
  }
}
