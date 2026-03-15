import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/models/cart_data.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/cores/models/category.dart';
import 'package:mepov/features/products/view/bloc/category_bloc.dart';
import 'package:mepov/features/sale/cart/view/bloc/cart_bloc.dart';
import 'package:mepov/features/sale/product/view/bloc/sale_product_bloc.dart';
import 'package:mepov/features/sale/product/view/components/sale_product_list_view.dart';

// ─────────────────────────────────────────────
//  SALE PRODUCT SCREEN
// ─────────────────────────────────────────────

class SaleProductScreen extends StatefulWidget {
  const SaleProductScreen({super.key});

  @override
  State<SaleProductScreen> createState() => _SaleProductScreenState();
}

class _SaleProductScreenState extends State<SaleProductScreen> with NotificationMixin<SaleProductScreen> {
  final _searchController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _barcodeFocus = FocusNode();
  bool _filterActive = false;
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    context.read<SaleProductBloc>().add(const SaleProductInit());
    context.read<CategoryBloc>().add(const CategoryInit());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _barcodeController.dispose();
    _barcodeFocus.dispose();
    super.dispose();
  }

  void _onBarcodeSubmitted(String value) {
    final barcode = value.trim();
    if (barcode.isEmpty) return;
    _barcodeController.clear();
    context.read<SaleProductBloc>().add(SaleProductScanBarcode(barcode));
    // Remet le focus immédiatement pour le prochain scan
    Future.microtask(() => _barcodeFocus.requestFocus());
  }

  // ── Toggle filtre ─────────────────────────────
  void _toggleFilter() {
    final next = !_filterActive;
    setState(() => _filterActive = next);
    context.read<SaleProductBloc>().add(SaleProductFilterAvailable(next));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SaleProductBloc, SaleProductState>(
      listener: (context, state) {
        if (state is SaleProductError) showError(state.message);

        if (state is SaleProductBarcodeFound) {
          final p = state.product;
          if (p.quantity <= 0) {
            showError('${p.name} est en rupture de stock');
            return;
          }
          context.read<CartBloc>().add(CartAdd(
            CartData(
              productId: p.id,
              name: p.name,
              description: p.description,
              quantity: 1,
              price: p.price,
              max: p.quantity,
              discount: 0,
            ),
            p.quantity,
          ));
          showSuccess('${p.name} ajouté au panier');
        }

        if (state is SaleProductBarcodeNotFound) {
          showError('Aucun produit pour le code : ${state.barcode}');
        }
      },
      child: BlocBuilder<SaleProductBloc, SaleProductState>(
        builder: (context, state) {
          final products = state is SaleProductLoaded ? state.products : <Product>[];
          final bloc = context.read<SaleProductBloc>();
          final total = bloc.productsCount;
          final available = bloc.availableCount;

          return BaseScreenLayout(
            header: ScreenHeader(
              title: 'Produits',
              subtitle: _buildSubtitle(products.length, available),
              icon: FontAwesomeIcons.box,
              actions: [_buildFilterButton(available, total)],
            ),
            body: Column(
              children: [
                const SizedBox(height: AppSpacing.md),
                _BarcodeField(
                  controller: _barcodeController,
                  focusNode: _barcodeFocus,
                  onSubmitted: _onBarcodeSubmitted,
                ),
                const SizedBox(height: AppSpacing.sm),
                BlocBuilder<CategoryBloc, CategoryState>(
                  builder: (context, catState) {
                    final categories = catState is CategoryLoaded ? catState.categories : <Category>[];
                    if (categories.isEmpty) return const SizedBox.shrink();
                    return _CategoryChipsRow(
                      categories: categories,
                      selected: _selectedCategoryId,
                      onSelected: (id) {
                        setState(() => _selectedCategoryId = id);
                        context.read<SaleProductBloc>().add(SaleProductFilterByCategory(id));
                      },
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                AppSearchBar(
                  controller: _searchController,
                  hint: 'Rechercher un produit...',
                  onChanged: (query) => context.read<SaleProductBloc>().add(SaleProductSearch(query)),
                  onClear: () => context.read<SaleProductBloc>().add(const SaleProductSearch('')),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: ContentSwitcher<Product>(
                    data: products,
                    isLoading: state is SaleProductLoading,
                    error: state is SaleProductError ? state.message : null,
                    emptyIcon: FontAwesomeIcons.boxOpen,
                    emptyMessage: 'Aucun produit',
                    emptySubtitle: state is SaleProductLoaded
                        ? 'Aucun produit disponible'
                        : 'Sélectionnez un filtre pour commencer',
                    onRetry: () => context.read<SaleProductBloc>().add(const SaleProductInit()),
                    onBuildSuccess: (items) => SaleProductListView(products: items),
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
  Widget _buildSubtitle(int count, int available) {
    return Text(
      '$count produit${count > 1 ? 's' : ''} ($available disponibles)',
      style: const TextStyle(
        fontFamily: 'Sora',
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
      ),
    );
  }

  // ── Bouton filtre toggle ───────────────────────
  Widget _buildFilterButton(int available, int total) {
    final hasUnavailable = total > available;

    // Si tous les produits sont disponibles → bouton désactivé
    if (!hasUnavailable && !_filterActive) {
      return ActionButton(
        label: available.toString(),
        icon: FontAwesomeIcons.check,
        size: ActionButtonSize.small,
        variant: ActionButtonVariant.success,
        onPressed: () {},
      );
    }

    return _filterActive
        // Filtre actif → bouton "Tout afficher" pour revenir à l'état initial
        ? ActionButton(
            label: 'Tout afficher',
            icon: FontAwesomeIcons.xmark,
            size: ActionButtonSize.small,
            variant: ActionButtonVariant.outlined,
            onPressed: _toggleFilter,
          )
        // Filtre inactif → bouton "Disponibles"
        : ActionButton(
            label: '$available disponibles',
            icon: FontAwesomeIcons.check,
            size: ActionButtonSize.small,
            variant: ActionButtonVariant.success,
            onPressed: _toggleFilter,
          );
  }
}

// ─────────────────────────────────────────────
//  CATEGORY CHIPS ROW
// ─────────────────────────────────────────────

class _CategoryChipsRow extends StatelessWidget {
  const _CategoryChipsRow({required this.categories, required this.selected, required this.onSelected});

  final List<Category> categories;
  final int? selected;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _Chip(label: 'Tout', color: AppColors.accent, isSelected: selected == null, onTap: () => onSelected(null)),
          ...categories.map(
            (cat) => _Chip(
              label: cat.name,
              color: cat.color,
              isSelected: selected == cat.id,
              onTap: () => onSelected(cat.id),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color, required this.isSelected, required this.onTap});

  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.18) : AppColors.bgElevated,
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(
              color: isSelected ? color.withValues(alpha: 0.6) : AppColors.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? color : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  BARCODE SCAN FIELD
// ─────────────────────────────────────────────

class _BarcodeField extends StatelessWidget {
  const _BarcodeField({
    required this.controller,
    required this.focusNode,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: true,
      style: const TextStyle(
        fontFamily: 'JetBrainsMono',
        fontSize: 13,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: 'Scanner un code-barres...',
        hintStyle: const TextStyle(
          fontFamily: 'Sora',
          fontSize: 13,
          color: AppColors.textMuted,
        ),
        prefixIcon: const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: FaIcon(FontAwesomeIcons.barcode, size: 16, color: AppColors.textSecondary),
        ),
        filled: true,
        fillColor: AppColors.bgElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
      ),
      onSubmitted: onSubmitted,
    );
  }
}
