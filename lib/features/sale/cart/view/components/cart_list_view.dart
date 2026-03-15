import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/cart_data.dart';
import 'package:mepov/cores/themes/app_theme.dart';

// ─────────────────────────────────────────────
//  CART LIST VIEW
// ─────────────────────────────────────────────

class CartListView extends StatelessWidget {
  const CartListView({super.key, required this.carts, this.onEdit, this.onDelete});

  final List<CartData> carts;
  final ValueChanged<CartData>? onEdit;
  final ValueChanged<CartData>? onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: carts.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, i) => _CartItem(cart: carts[i], index: i, onEdit: onEdit, onDelete: onDelete),
    );
  }
}

// ─────────────────────────────────────────────
//  CART ITEM
// ─────────────────────────────────────────────

class _CartItem extends StatefulWidget {
  const _CartItem({required this.cart, required this.index, this.onEdit, this.onDelete});

  final CartData cart;
  final int index;
  final ValueChanged<CartData>? onEdit;
  final ValueChanged<CartData>? onDelete;

  @override
  State<_CartItem> createState() => _CartItemState();
}

class _CartItemState extends State<_CartItem> {
  bool _hovered = false;

  CartData get c => widget.cart;

  bool get hasDiscount => c.discount > 0;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: _hovered ? AppColors.bgElevated : AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: _hovered ? AppColors.accent.withValues(alpha: 0.25) : AppColors.border),
        ),
        child: Row(
          children: [
            // ── Index ─────────────────────────
            _IndexBadge(index: widget.index),
            const SizedBox(width: AppSpacing.md),

            // ── Nom ───────────────────────────
            Expanded(
              flex: 3,
              child: Text(
                c.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),

            // ── Qté ───────────────────────────
            _CartCell(label: 'Qté', value: '× ${c.quantity}', valueColor: AppColors.textPrimary),
            const SizedBox(width: AppSpacing.sm),

            // ── Prix unitaire ─────────────────
            _CartCell(label: 'Prix', value: Convert.intToCurrency(c.price)),
            const SizedBox(width: AppSpacing.sm),

            // ── Réduction (affichée seulement si > 0) ──
            if (hasDiscount) ...[
              _CartCell(
                label: 'Réduction',
                value: '- ${Convert.intToCurrency(c.discount)}',
                valueColor: AppColors.danger,
              ),
              const SizedBox(width: AppSpacing.sm),
            ],

            // ── Total ─────────────────────────
            _CartCell(
              label: 'Total',
              value: Convert.intToCurrency(c.totalPrice),
              valueColor: AppColors.accent,
              bold: true,
            ),
            const SizedBox(width: AppSpacing.md),

            // ── Actions ───────────────────────
            AnimatedOpacity(
              duration: const Duration(milliseconds: 150),
              opacity: _hovered ? 1.0 : 0.4,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ActionIcon(
                    icon: FontAwesomeIcons.pen,
                    color: AppColors.accent,
                    tooltip: 'Modifier',
                    onPressed: () => widget.onEdit?.call(c),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  _ActionIcon(
                    icon: FontAwesomeIcons.trash,
                    color: AppColors.danger,
                    tooltip: 'Supprimer',
                    onPressed: () => widget.onDelete?.call(c),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  INDEX BADGE
// ─────────────────────────────────────────────

class _IndexBadge extends StatelessWidget {
  const _IndexBadge({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.border),
      ),
      child: SizedBox(
        width: 26,
        height: 26,
        child: Center(
          child: Text(
            '${index + 1}',
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CART CELL  (label + value)
// ─────────────────────────────────────────────

class _CartCell extends StatelessWidget {
  const _CartCell({required this.label, required this.value, this.valueColor, this.bold = false});

  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 9,
            fontWeight: FontWeight.w500,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 12,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
            color: valueColor ?? AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  ACTION ICON
// ─────────────────────────────────────────────

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({required this.icon, required this.color, required this.tooltip, required this.onPressed});

  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onPressed,
        child: DecoratedBox(
          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Icon(icon, size: 12, color: color),
          ),
        ),
      ),
    );
  }
}
