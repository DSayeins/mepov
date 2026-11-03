import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/cores/widgets/app_table.dart';
import 'package:mepov/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';

// ─────────────────────────────────────────────
//  PRODUCT PANEL
// ─────────────────────────────────────────────

class SaleProductPanel extends StatefulWidget {
  const SaleProductPanel({super.key, this.refund = false});

  /// Mode remboursement : un article sans stock peut être ajouté.
  final bool refund;

  @override
  State<SaleProductPanel> createState() => _SaleProductPanelState();
}

class _SaleProductPanelState extends State<SaleProductPanel> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    context.read<ProductBloc>().add(const LoadProductsRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: AppSpacing.lg),
          _buildSearch(),
          const SizedBox(height: AppSpacing.lg),
          Expanded(child: _buildTable(context)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.productTitle, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.xs),
            BlocBuilder<ProductBloc, ProductState>(
              buildWhen: (_, curr) => curr is ProductLoaded || curr is ProductLoading,
              builder: (context, state) {
                final count = state is ProductLoaded ? state.products.length : 0;
                return Text(AppTexts.saleProductCount(count), style: AppTextStyles.bodySm);
              },
            ),
          ],
        ),
        const Spacer(),
        AppRefreshButton(onTap: () => context.read<ProductBloc>().add(const LoadProductsRequested())),
      ],
    );
  }

  Widget _buildSearch() {
    return _SaleSearchField(
      query: _query,
      onChanged: (q) => setState(() => _query = q),
      onSubmitted: _onSubmitted,
    );
  }

  /// Recherche par nom ou par code-barres.
  static bool _matches(Product p, String query) {
    final q = query.trim().toLowerCase();
    return p.name.toLowerCase().contains(q) || (p.barcode?.toLowerCase().contains(q) ?? false);
  }

  /// Entrée dans la recherche (ou douchette : code puis Entrée) : ajoute l'article dont le code-barres
  /// correspond exactement, sinon l'unique résultat. Retourne vrai si la recherche doit être vidée.
  bool _onSubmitted(String query) {
    final q = query.trim();
    final productState = context.read<ProductBloc>().state;
    if (q.isEmpty || productState is! ProductLoaded) return false;

    final all = productState.products;
    final byBarcode = all.where((p) => p.barcode == q).toList();
    final results = byBarcode.isNotEmpty ? byBarcode : all.where((p) => _matches(p, q)).toList();
    if (results.length != 1) {
      if (results.isEmpty) context.showSnackBar(AppTexts.saleScanNotFound, type: SnackBarType.error);
      return false;
    }
    return _addProduct(results.single);
  }

  /// Ajoute [p] au panier, ou augmente sa quantité s'il y est déjà ; hors remboursement, dans la
  /// limite du stock. Retourne vrai si l'article a été ajouté.
  bool _addProduct(Product p) {
    final cartBloc = context.read<CartBloc>();
    final cartState = cartBloc.state;
    final inCart = cartState is CartReady
        ? cartState.items.where((i) => i.productId == p.id).firstOrNull
        : null;
    final quantity = (inCart?.quantity ?? 0) + 1;
    if (!widget.refund && quantity > p.quantity) {
      context.showSnackBar(AppTexts.saleOutOfStock, type: SnackBarType.error);
      return false;
    }
    if (inCart != null) {
      cartBloc.add(CartQuantityUpdated(productId: p.id, quantity: quantity));
    } else {
      cartBloc.add(
        AddToCartRequested(
          SaleItem(productId: p.id, productName: p.name, quantity: 1, unitPrice: p.price, id: '', saleId: ''),
        ),
      );
    }
    return true;
  }

  Widget _buildTable(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, productState) {
        final isLoading = productState is ProductLoading || productState is ProductInitial;
        final all = productState is ProductLoaded ? productState.products : <Product>[];
        final products = _query.isEmpty
            ? all
            : all.where((p) => _matches(p, _query)).toList();

        return BlocBuilder<CartBloc, CartState>(
          builder: (context, cartState) {
            return AppTable<Product>(
              isLoading: isLoading,
              error: productState is ProductFailure ? productState.message : null,
              onRetry: () => context.read<ProductBloc>().add(const LoadProductsRequested()),
              items: products,
              emptyIcon: Icons.inventory_2_outlined,
              emptyTitle: AppTexts.noData,
              isFiltered: _query.isNotEmpty && all.isNotEmpty,
              rowHeight: 52,
              onRowTap: (p) => _addProduct(p),
              columns: [
                AppTableColumn(
                  label: AppTexts.productName,
                  flex: 4,
                  cellBuilder: (p) => Text(
                    p.name,
                    style: p.isOutOfStock
                        ? AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted)
                        : AppTextStyles.bodyMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                AppTableColumn(
                  label: AppTexts.productPrice,
                  width: const AppColumnWidth.intrinsic(min: 80, max: 160),
                  alignment: Alignment.centerRight,
                  cellBuilder: (p) => _SalePriceCell(price: p.price, dimmed: p.isOutOfStock),
                ),
                AppTableColumn(
                  label: AppTexts.productQuantity,
                  width: const AppColumnWidth.intrinsic(),
                  cellBuilder: (p) => _SaleStockCell(product: p),
                ),
              ],
              actionsBuilder: (p) {
                if (p.isOutOfStock && !widget.refund) return [];
                // Déjà au panier : la coche le signale, le bouton augmente la quantité.
                final inCart = cartState is CartReady && cartState.contains(p.id);
                return [if (inCart) const _InCartIndicator(), _AddProductButton(onTap: () => _addProduct(p))];
              },
            );
          },
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  SEARCH FIELD
// ─────────────────────────────────────────────

class _SaleSearchField extends StatefulWidget {
  const _SaleSearchField({required this.query, required this.onChanged, required this.onSubmitted});

  final String query;
  final ValueChanged<String> onChanged;

  /// Retourne vrai si la recherche doit être vidée (article ajouté).
  final bool Function(String) onSubmitted;

  @override
  State<_SaleSearchField> createState() => _SaleSearchFieldState();
}

class _SaleSearchFieldState extends State<_SaleSearchField> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.query);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _clear() {
    _ctrl.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    // Échap vide la recherche (le focus reste dans le champ, prêt pour le code suivant).
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): _clear},
      child: SizedBox(
        height: 38,
        child: TextField(
          controller: _ctrl,
          autofocus: true,
          onChanged: widget.onChanged,
          onSubmitted: (q) {
            if (widget.onSubmitted(q)) {
              _ctrl.clear();
              widget.onChanged('');
            }
          },
          // Garde le focus après Entrée : la douchette enchaîne les codes.
          onEditingComplete: () {},
          style: AppTextStyles.bodySm.copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: AppTexts.saleSearchHint,
            hintStyle: AppTextStyles.bodySm.copyWith(color: AppColors.textMuted),
            prefixIcon: const Icon(Icons.search_rounded, size: 16, color: AppColors.textMuted),
            // Bouton : atteignable au clavier (Tab, Entrée), avec son info-bulle.
            suffixIcon: widget.query.isNotEmpty
                ? IconButton(
                    onPressed: _clear,
                    tooltip: AppTexts.searchClear,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.close_rounded, size: 14, color: AppColors.textMuted),
                  )
                : null,
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            border: OutlineInputBorder(
              borderRadius: AppRadius.small,
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.small,
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppRadius.small,
              borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
            ),
            filled: true,
            fillColor: AppColors.bgSurface,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  ADD PRODUCT BUTTON
// ─────────────────────────────────────────────

class _AddProductButton extends StatefulWidget {
  const _AddProductButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_AddProductButton> createState() => _AddProductButtonState();
}

class _AddProductButtonState extends State<_AddProductButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final highlighted = _hovered || _focused;
    // Au clavier : Tab pour le focus, Entrée ou Espace pour ajouter ; contour accent au focus.
    return Tooltip(
      message: AppTexts.saleAddProduct,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap())},
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: highlighted ? AppColors.success : AppColors.successSoft,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              // Bordure transparente hors focus : la taille du bouton ne change pas.
              border: Border.all(color: _focused ? AppColors.accent : Colors.transparent),
            ),
            child: Icon(Icons.add_rounded, size: 14, color: highlighted ? Colors.white : AppColors.success),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  IN-CART INDICATOR
// ─────────────────────────────────────────────

class _InCartIndicator extends StatelessWidget {
  const _InCartIndicator();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(color: AppColors.successSoft, borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: const Icon(Icons.check_rounded, size: 14, color: AppColors.success),
    );
  }
}

// ─────────────────────────────────────────────
//  PRICE CELL
// ─────────────────────────────────────────────

class _SalePriceCell extends StatelessWidget {
  const _SalePriceCell({required this.price, this.dimmed = false});

  final int price;
  final bool dimmed;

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
        style: AppTextStyles.amountXs.copyWith(color: dimmed ? AppColors.textMuted : null),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  STOCK CELL
// ─────────────────────────────────────────────

class _SaleStockCell extends StatelessWidget {
  const _SaleStockCell({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    if (product.isOutOfStock) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
          decoration: BoxDecoration(color: AppColors.dangerSoft, borderRadius: BorderRadius.circular(AppRadius.sm)),
          // Quantité réelle : un stock négatif signale un écart à corriger.
          child: Text(
            '${product.quantity}',
            style: AppTextStyles.captionMedium.copyWith(fontWeight: FontWeight.w600, color: AppColors.danger),
          ),
        ),
      );
    }

    if (product.isLowStock) {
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
                '${product.quantity}',
                style: AppTextStyles.captionMedium.copyWith(fontWeight: FontWeight.w600, color: AppColors.warning),
              ),
            ],
          ),
        ),
      );
    }

    return Text('${product.quantity}', style: AppTextStyles.body);
  }
}
