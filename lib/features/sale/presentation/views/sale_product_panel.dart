import 'package:flutter/material.dart';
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
import 'package:mepov/cores/widgets/app_search_field.dart';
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
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();
  String _query = '';

  /// « 3*riz » : 3 unités de « riz ». Trois chiffres au plus : un code-barres suivi de « * » n'est pas une
  /// quantité.
  static final _quantityPrefix = RegExp(r'^\s*(\d{1,3})\s*\*(.*)$');

  /// Quantité demandée devant « * » (null sans quantité valable), et texte à rechercher.
  static (int?, String) _parse(String query) {
    final match = _quantityPrefix.firstMatch(query);
    final quantity = match == null ? 0 : int.parse(match.group(1)!);
    return quantity > 0 ? (quantity, match!.group(2)!.trim()) : (null, query.trim());
  }

  @override
  void initState() {
    super.initState();
    context.read<ProductBloc>().add(const LoadProductsRequested());
    FocusManager.instance.addListener(_keepSearchFocus);
  }

  /// Quand plus rien n'a le focus dans l'écran de vente (clic hors d'un champ, montant ou quantité validés,
  /// vente enregistrée), il revient dans la recherche : le scan suivant est saisi. Un champ, un bouton
  /// atteint au clavier ou une fenêtre gardent le leur.
  void _keepSearchFocus() {
    final screen = _searchFocus.enclosingScope;
    if (screen != null && FocusManager.instance.primaryFocus == screen) _searchFocus.requestFocus();
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_keepSearchFocus);
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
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
            // Titre de panneau : le titre de l'écran est porté par le fil d'Ariane (« Vente »).
            Text(AppTexts.saleProductsTitle, style: AppTextStyles.h3),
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
    return AppSearchField(
      controller: _searchCtrl,
      focusNode: _searchFocus,
      width: null,
      hint: AppTexts.saleSearchHint,
      autofocus: true,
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
  /// correspond exactement, sinon l'unique résultat, dans la quantité écrite devant « * ». Retourne vrai si la recherche doit être vidée.
  bool _onSubmitted(String query) {
    final (quantity, q) = _parse(query);
    final productState = context.read<ProductBloc>().state;
    if (q.isEmpty || productState is! ProductLoaded) return false;

    final all = productState.products;
    final byBarcode = all.where((p) => p.barcode == q).toList();
    final results = byBarcode.isNotEmpty ? byBarcode : all.where((p) => _matches(p, q)).toList();
    if (results.length != 1) {
      if (results.isEmpty) context.showSnackBar(AppTexts.saleScanNotFound, type: SnackBarType.error);
      return false;
    }
    return _addProduct(results.single, quantity ?? 1);
  }

  /// Clic sur une ligne ou sur « + » : même quantité que devant « * » ; la recherche est alors vidée, pour
  /// ne pas l'ajouter deux fois.
  void _onProductTap(Product p) {
    final (quantity, _) = _parse(_query);
    if (!_addProduct(p, quantity ?? 1) || quantity == null) return;
    _searchCtrl.clear();
    setState(() => _query = '');
  }

  /// Ajoute [added] unités de [p] au panier, en plus de celles qui y sont déjà ; hors remboursement, dans la
  /// limite du stock. Retourne vrai si l'article a été ajouté.
  bool _addProduct(Product p, int added) {
    final cartBloc = context.read<CartBloc>();
    final cartState = cartBloc.state;
    final inCart = cartState is CartReady
        ? cartState.items.where((i) => i.productId == p.id).firstOrNull
        : null;
    final quantity = (inCart?.quantity ?? 0) + added;
    if (!widget.refund && quantity > p.quantity) {
      context.showSnackBar(AppTexts.saleOutOfStock, type: SnackBarType.error);
      return false;
    }
    if (inCart != null) {
      cartBloc.add(CartQuantityUpdated(productId: p.id, quantity: quantity));
    } else {
      cartBloc.add(
        AddToCartRequested(
          SaleItem(productId: p.id, productName: p.name, quantity: added, unitPrice: p.price, id: '', saleId: ''),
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
        final (_, search) = _parse(_query);
        final products = search.isEmpty ? all : all.where((p) => _matches(p, search)).toList();

        return BlocBuilder<CartBloc, CartState>(
          builder: (context, cartState) {
            return AppTable<Product>(
              isLoading: isLoading,
              error: productState is ProductFailure ? productState.message : null,
              onRetry: () => context.read<ProductBloc>().add(const LoadProductsRequested()),
              items: products,
              emptyIcon: Icons.inventory_2_outlined,
              emptyTitle: AppTexts.noData,
              isFiltered: search.isNotEmpty && all.isNotEmpty,
              rowHeight: 52,
              onRowTap: _onProductTap,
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
                return [if (inCart) const _InCartIndicator(), _AddProductButton(onTap: () => _onProductTap(p))];
              },
            );
          },
        );
      },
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
    return Semantics(
      container: true,
      button: true,
      label: AppTexts.saleAddProduct,
      child: Tooltip(
        message: AppTexts.saleAddProduct,
        excludeFromSemantics: true,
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
      child: const Icon(
        Icons.check_rounded,
        size: 14,
        color: AppColors.success,
        semanticLabel: AppTexts.saleInCart,
      ),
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
              const Icon(
                Icons.warning_amber_rounded,
                size: 11,
                color: AppColors.warning,
                semanticLabel: AppTexts.productStatsLowStock,
              ),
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
