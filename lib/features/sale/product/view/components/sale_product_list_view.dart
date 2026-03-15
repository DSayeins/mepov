import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/features/sale/cart/view/bloc/cart_bloc.dart';
import 'package:mepov/features/sale/cart/view/components/cart_add_form.dart';

// ─────────────────────────────────────────────
//  SALE PRODUCT LIST VIEW
// ─────────────────────────────────────────────

class SaleProductListView extends StatelessWidget {
  const SaleProductListView({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      buildWhen: (_, s) => s is CartUpdated || s is CartEmptied || s is CartInitial,
      builder: (context, cartState) {
        final cartIds = context.read<CartBloc>().carts.map((c) => c.productId).toSet();
        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: products.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, index) => _SaleProductCard(
            product: products[index],
            inCart: cartIds.contains(products[index].id),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  PRODUCT CARD
// ─────────────────────────────────────────────

class _SaleProductCard extends StatefulWidget {
  const _SaleProductCard({required this.product, required this.inCart});
  final Product product;
  final bool inCart;

  @override
  State<_SaleProductCard> createState() => _SaleProductCardState();
}

class _SaleProductCardState extends State<_SaleProductCard> {
  bool _hovered = false;

  Product get p => widget.product;

  // ── Stock status ─────────────────────────────
  _StockStatus get _status {
    if (p.quantity <= 0) return _StockStatus.empty;
    if (p.quantity < p.alert) return _StockStatus.critical;
    if (p.quantity <= p.alert + 10) return _StockStatus.low;
    return _StockStatus.ok;
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    final enabled = status != _StockStatus.empty && !widget.inCart;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: widget.inCart
              ? AppColors.accent.withValues(alpha: 0.05)
              : (_hovered && enabled ? AppColors.bgElevated : AppColors.bgSurface),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: widget.inCart
                ? AppColors.accent.withValues(alpha: 0.3)
                : (_hovered && enabled ? status.borderColor : AppColors.border),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Row(
            children: [
              // ── Indicateur stock ──────────────
              _StockIndicator(status: widget.inCart ? _StockStatus.ok : status),
              const SizedBox(width: AppSpacing.md),

              // ── Nom + barcode ─────────────────
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: widget.inCart ? AppColors.accent : (enabled ? AppColors.textPrimary : AppColors.textMuted),
                      ),
                    ),
                    if (p.barcode.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        p.barcode,
                        style: const TextStyle(fontFamily: 'Sora', fontSize: 10, color: AppColors.textMuted),
                      ),
                    ],
                  ],
                ),
              ),

              // ── Quantité ──────────────────────
              Expanded(
                child: _StockBadge(status: status, quantity: p.quantity),
              ),

              // ── Prix ──────────────────────────
              Expanded(
                child: Text(
                  Convert.intToCurrency(p.price),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),

              // ── Bouton ajouter / dans le panier ──
              widget.inCart
                  ? _InCartBadge()
                  : _AddButton(
                      enabled: enabled,
                      onTap: () => showDialog(
                        context: context,
                        builder: (_) => CartAddForm(product: p),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  STOCK STATUS
// ─────────────────────────────────────────────

enum _StockStatus { ok, low, critical, empty }

extension _StockStatusX on _StockStatus {
  Color get color => switch (this) {
    _StockStatus.ok => AppColors.success,
    _StockStatus.low => AppColors.warning,
    _StockStatus.critical => AppColors.danger,
    _StockStatus.empty => AppColors.textMuted,
  };

  Color get bgColor => switch (this) {
    _StockStatus.ok => const Color(0x1A34C984),
    _StockStatus.low => const Color(0x1AF59E0B),
    _StockStatus.critical => const Color(0x1AEF4444),
    _StockStatus.empty => const Color(0x0FFFFFFF),
  };

  Color get borderColor => switch (this) {
    _StockStatus.ok => const Color(0x3334C984),
    _StockStatus.low => const Color(0x33F59E0B),
    _StockStatus.critical => const Color(0x33EF4444),
    _StockStatus.empty => AppColors.border,
  };

  String get label => switch (this) {
    _StockStatus.ok => 'En stock',
    _StockStatus.low => 'Stock bas',
    _StockStatus.critical => 'Critique',
    _StockStatus.empty => 'Épuisé',
  };
}

// ─────────────────────────────────────────────
//  STOCK INDICATOR  (barre colorée à gauche)
// ─────────────────────────────────────────────

class _StockIndicator extends StatelessWidget {
  const _StockIndicator({required this.status});
  final _StockStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 4,
      height: 36,
      decoration: BoxDecoration(color: status.color, borderRadius: BorderRadius.circular(4)),
    );
  }
}

// ─────────────────────────────────────────────
//  STOCK BADGE
// ─────────────────────────────────────────────

class _StockBadge extends StatelessWidget {
  const _StockBadge({required this.status, required this.quantity});
  final _StockStatus status;
  final int quantity;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: status.bgColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: status.borderColor),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          child: Text(
            quantity > 0 ? '$quantity' : status.label,
            style: TextStyle(fontFamily: 'Sora', fontSize: 11, fontWeight: FontWeight.w600, color: status.color),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  IN CART BADGE
// ─────────────────────────────────────────────

class _InCartBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
      ),
      child: const SizedBox(
        width: 34,
        height: 34,
        child: Center(
          child: Icon(FontAwesomeIcons.cartShopping, size: 12, color: AppColors.accent),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  ADD BUTTON
// ─────────────────────────────────────────────

class _AddButton extends StatelessWidget {
  const _AddButton({required this.enabled, required this.onTap});
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: enabled ? AppColors.accent.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: enabled ? AppColors.accent.withValues(alpha: 0.4) : AppColors.border),
        ),
        child: Icon(FontAwesomeIcons.plus, size: 13, color: enabled ? AppColors.accent : AppColors.textMuted),
      ),
    );
  }
}
