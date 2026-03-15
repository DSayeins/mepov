import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/themes/app_theme.dart';

// Marge au-dessus du seuil d'alerte pour considérer un stock "faible".
// Doit rester en phase avec _kLowStockMargin dans product_controller.dart.
const _kLowStockMargin = 10;

// ─── Colonnes (partagées avec _TableHeader) ───
const kColStock = 120.0;
const kColPrice = 120.0;
const kColActions = 168.0;
const kColStatusBar = 4.0;
const kColGap = 8.0; // AppSpacing.sm
const kColIndex = 32.0;

class ProductListItem extends StatefulWidget {
  const ProductListItem({
    super.key,
    required this.product,
    required this.index,
    this.user,
    this.onEdit,
    this.onDelete,
    this.onShowHistory,
    this.onTap,
  });

  final Product product;
  final int index;
  final User? user;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onShowHistory;
  final VoidCallback? onTap;

  @override
  State<ProductListItem> createState() => _ProductListItemState();
}

class _ProductListItemState extends State<ProductListItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor();

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: _isHovered ? AppColors.bgHover : AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: _isHovered
                ? AppColors.accent.withValues(alpha: 0.25)
                : AppColors.border,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Barre de statut ──
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: kColStatusBar,
                    color: statusColor.withValues(alpha: _isHovered ? 1.0 : 0.55),
                  ),

                const SizedBox(width: kColGap),

                // ── Numéro de ligne ──
                Center(child: _IndexBadge(index: widget.index + 1)),

                const SizedBox(width: kColGap),

                // ── Nom + référence ──
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md),
                    child: _buildProductHeader(),
                  ),
                ),

                // ── Stock ──
                _buildVerticalDivider(),
                SizedBox(
                    width: kColStock,
                    child: _buildStockSection(statusColor: statusColor)),

                // ── Prix ──
                _buildVerticalDivider(),
                SizedBox(
                    width: kColPrice,
                    child: _buildMetricSection(
                      label: 'PRIX UNIT.',
                      value: Convert.intToCurrency(widget.product.price),
                      valueColor: AppColors.accent,
                    )),

                // ── Actions ──
                _buildVerticalDivider(),
                SizedBox(
                  width: kColActions,
                  child: Center(child: _buildActionBar()),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  }

  Widget _buildProductHeader() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.product.name,
          style: AppTextStyles.bodyStrong
              .copyWith(fontSize: 13, letterSpacing: -0.3),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          widget.product.barcode.isNotEmpty
              ? widget.product.barcode
              : 'SANS RÉFÉRENCE',
          style: AppTextStyles.bodySmall.copyWith(fontSize: 10),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildStockSection({required Color statusColor}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _StockBadge(
          quantity: widget.product.quantity,
          alertLevel: widget.product.alert,
          statusColor: statusColor,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text('STOCK', style: AppTextStyles.label.copyWith(fontSize: 9)),
      ],
    );
  }

  Widget _buildMetricSection({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: AppTextStyles.amountLarge
              .copyWith(fontSize: 14, color: valueColor),
        ),
        const SizedBox(height: 2),
        Text(label, style: AppTextStyles.label.copyWith(fontSize: 9)),
      ],
    );
  }

  Widget _buildActionBar() {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ActionIconButton(
              icon: FontAwesomeIcons.clockRotateLeft,
              onPressed: widget.onShowHistory,
              tooltip: 'Historique',
              color: AppColors.textSecondary,
            ),
            _ActionIconButton(
              icon: FontAwesomeIcons.pen,
              onPressed: widget.onEdit,
              tooltip: 'Modifier',
              color: AppColors.accent,
            ),

            if (widget.user?.isAdmin == true)
              _ActionIconButton(
                icon: FontAwesomeIcons.trashCan,
                onPressed: widget.onDelete,
                tooltip: 'Supprimer',
                color: AppColors.danger,
                isDestructive: true,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return VerticalDivider(
      indent: AppSpacing.md,
      endIndent: AppSpacing.md,
      width: 1,
      thickness: 1,
      color: AppColors.border.withValues(alpha: 0.5),
    );
  }

  Color _getStatusColor() {
    final q = widget.product.quantity;
    final a = widget.product.alert;
    if (q <= a) return AppColors.danger;
    if (q <= a + _kLowStockMargin) return AppColors.warning;
    return AppColors.success;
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
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border),
      ),
      child: SizedBox(
        width: kColIndex,
        height: kColIndex,
        child: Center(
          child: Text(
            index.toString().padLeft(2, '0'),
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 10,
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
//  STOCK BADGE
// ─────────────────────────────────────────────

class _StockBadge extends StatelessWidget {
  const _StockBadge(
      {required this.quantity,
      required this.alertLevel,
      required this.statusColor});

  final int quantity;
  final int alertLevel;
  final Color statusColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_getIcon(), size: 11, color: statusColor),
            const SizedBox(width: AppSpacing.xs),
            Text(
              '$quantity',
              style: AppTextStyles.badge.copyWith(
                  color: statusColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIcon() {
    if (quantity <= alertLevel) return FontAwesomeIcons.triangleExclamation;
    if (quantity <= alertLevel + _kLowStockMargin) {
      return FontAwesomeIcons.circleExclamation;
    }
    return FontAwesomeIcons.circleCheck;
  }
}

// ─────────────────────────────────────────────
//  ACTION ICON BUTTON
// ─────────────────────────────────────────────

class _ActionIconButton extends StatefulWidget {
  const _ActionIconButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    required this.color,
    this.isDestructive = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final Color color;
  final bool isDestructive;

  @override
  State<_ActionIconButton> createState() => _ActionIconButtonState();
}

class _ActionIconButtonState extends State<_ActionIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 34,
      child: Tooltip(
        message: widget.tooltip,
        waitDuration: const Duration(milliseconds: 400),
        child: InkWell(
          onTap: widget.onPressed,
          onHover: (hovered) => setState(() => _hovered = hovered),
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            decoration: BoxDecoration(
              color: _hovered
                  ? widget.color.withValues(alpha: 0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              widget.icon,
              size: 13,
              color: _hovered && !widget.isDestructive
                  ? widget.color
                  : widget.color.withValues(alpha: 0.75),
            ),
          ),
        ),
      ),
    );
  }
}
