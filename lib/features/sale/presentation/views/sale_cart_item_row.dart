part of 'sale_cart_panel.dart';

// ─────────────────────────────────────────────
//  CART ITEM ROW
// ─────────────────────────────────────────────

class _CartItemRow extends StatefulWidget {
  const _CartItemRow({
    required this.item,
    this.maxQuantity,
    required this.onRemove,
    required this.onQuantityChanged,
    this.onReductionChanged,
  });

  final SaleItem item;
  final int? maxQuantity;
  final VoidCallback onRemove;
  final ValueChanged<int> onQuantityChanged;
  final ValueChanged<int>? onReductionChanged;

  @override
  State<_CartItemRow> createState() => _CartItemRowState();
}

class _CartItemRowState extends State<_CartItemRow> {
  @override
  Widget build(BuildContext context) {
    final scale = _s(context);
    final canIncrease = widget.maxQuantity == null || widget.item.quantity < widget.maxQuantity!;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: 6 * scale),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.item.productName,
                  style: TextStyle(fontSize: 13 * scale, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: scale),
                Text(
                  AppTexts.saleUnitPrice(Convert.numberToDisplay(widget.item.unitPrice)),
                  style: TextStyle(fontSize: 11 * scale, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _QuantityControls(
            quantity: widget.item.quantity,
            maxQuantity: widget.maxQuantity,
            canIncrease: canIncrease,
            onDecrease: () => widget.onQuantityChanged(widget.item.quantity - 1),
            onIncrease: () => widget.onQuantityChanged(widget.item.quantity + 1),
            onSet: widget.onQuantityChanged,
          ),
          const SizedBox(width: AppSpacing.sm),
          _ReductionButton(
            productId: widget.item.productId,
            reduction: widget.item.reduction,
            maxReduction: widget.item.quantity * widget.item.unitPrice,
            onChanged: widget.onReductionChanged,
            locked: widget.item.hasPromotion,
          ),
          SizedBox(
            width: 80 * scale,
            child: Text(
              Convert.numberToDisplay(widget.item.subtotal),
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamilyMono,
                fontSize: 14 * scale,
                fontWeight: FontWeight.w700,
                color: AppColors.accent,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          AppTableAction(icon: Icons.close_rounded, hoverColor: AppColors.danger, onTap: widget.onRemove),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  REDUCTION BUTTON
// ─────────────────────────────────────────────

class _ReductionButton extends StatefulWidget {
  const _ReductionButton({
    required this.productId,
    required this.reduction,
    required this.maxReduction,
    this.onChanged,
    this.locked = false,
  });

  final String productId;
  final int reduction;
  final int maxReduction;
  final ValueChanged<int>? onChanged;
  final bool locked;

  @override
  State<_ReductionButton> createState() => _ReductionButtonState();
}

class _ReductionButtonState extends State<_ReductionButton> {
  void _openDialog(BuildContext context) {
    showSaleDiscountDialog(
      context: context,
      title: AppTexts.saleDiscount,
      base: widget.maxReduction,
      current: widget.reduction,
      onConfirm: widget.onChanged!,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasReduction = widget.reduction > 0;
    final canEdit = !widget.locked;

    return _Pressable(
      onTap: canEdit ? () => _openDialog(context) : null,
      builder: (focused) => Container(
        width: 68,
        color: focused ? AppColors.bgHover : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.locked)
              Padding(
                padding: const EdgeInsets.only(right: 2),
                child: Icon(Icons.lock_outline_rounded, size: 10, color: AppColors.accent.withValues(alpha: 0.6)),
              ),
            Text(
              hasReduction ? '-${Convert.numberToDisplay(widget.reduction)}' : '—',
              style: hasReduction
                  ? AppTextStyles.amountXs.copyWith(color: widget.locked ? AppColors.accent : AppColors.warning)
                  : AppTextStyles.amountXs.copyWith(color: AppColors.textMuted),
              textAlign: TextAlign.right,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  QUANTITY CONTROLS
// ─────────────────────────────────────────────

class _QuantityControls extends StatefulWidget {
  const _QuantityControls({
    required this.quantity,
    required this.canIncrease,
    required this.onDecrease,
    required this.onIncrease,
    required this.onSet,
    this.maxQuantity,
  });

  final int quantity;
  final int? maxQuantity;
  final bool canIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final ValueChanged<int> onSet;

  @override
  State<_QuantityControls> createState() => _QuantityControlsState();
}

class _QuantityControlsState extends State<_QuantityControls> {
  bool _editing = false;
  late final TextEditingController _ctrl;
  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController();
    _focus = FocusNode()..addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChanged);
    _focus.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!_focus.hasFocus && _editing) _commit();
  }

  void _startEditing() {
    _ctrl.text = '${widget.quantity}';
    setState(() => _editing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focus.requestFocus();
      _ctrl.selection = TextSelection(baseOffset: 0, extentOffset: _ctrl.text.length);
    });
  }

  void _commit() {
    final val = int.tryParse(_ctrl.text.trim()) ?? widget.quantity;
    final max = widget.maxQuantity;
    final clamped = val < 1 ? 1 : (max != null && val > max ? max : val);
    setState(() => _editing = false);
    if (clamped != widget.quantity) widget.onSet(clamped);
  }

  @override
  Widget build(BuildContext context) {
    final scale = _s(context);
    return Container(
      height: 28 * scale,
      decoration: BoxDecoration(
        border: Border.all(color: _editing ? AppColors.accent : AppColors.border, width: _editing ? 1.5 : 1),
        borderRadius: BorderRadius.circular(14 * scale),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QtyButton(icon: Icons.remove_rounded, onTap: widget.onDecrease),
          if (_editing)
            SizedBox(
              width: 36 * scale,
              child: TextField(
                controller: _ctrl,
                focusNode: _focus,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamilyMono,
                  fontSize: 12 * scale,
                  fontWeight: FontWeight.w600,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                onSubmitted: (_) => _commit(),
              ),
            )
          else
            _Pressable(
              onTap: _startEditing,
              cursor: SystemMouseCursors.text,
              builder: (focused) => Container(
                width: 28 * scale,
                color: focused ? AppColors.bgHover : null,
                child: Text(
                  '${widget.quantity}',
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamilyMono,
                    fontSize: 12 * scale,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          _QtyButton(icon: Icons.add_rounded, onTap: widget.canIncrease ? widget.onIncrease : null),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scale = _s(context);
    final enabled = onTap != null;
    return _Pressable(
      onTap: onTap,
      builder: (focused) => Container(
        width: 26 * scale,
        height: 26 * scale,
        color: focused ? AppColors.bgHover : null,
        child: Icon(icon, size: 13 * scale, color: enabled ? AppColors.textSecondary : AppColors.textMuted),
      ),
    );
  }
}
