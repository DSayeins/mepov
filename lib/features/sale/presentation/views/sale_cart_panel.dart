// ignore_for_file: public_member_api_docs, sort_constructors_first
part of 'sale_screen.dart';

// ─────────────────────────────────────────────
//  CART PANEL
// ─────────────────────────────────────────────

class _CartPanel extends StatefulWidget {
  const _CartPanel();

  @override
  State<_CartPanel> createState() => _CartPanelState();
}

class _CartPanelState extends State<_CartPanel> {
  PaymentMethod? _method;
  Client? _selectedClient;
  bool _isCredit = false;

  Color get _accentColor => switch (_method) {
    PaymentMethod.cash => AppColors.success,
    _ when _isCredit => AppColors.warning,
    _ => AppColors.accent,
  };

  void _onMethodChanged(PaymentMethod m) {
    setState(() => _method = m);
  }

  void _onCreditToggled(bool value) {
    setState(() {
      _isCredit = value;
      if (!value) _selectedClient = null;
      if (value) _method = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SaleBloc, SaleState>(
      listener: (context, state) {
        if (state is SaleCreated) {
          setState(() {
            _method = null;
            _isCredit = false;
            _selectedClient = null;
          });
        }
      },
      child: Container(
        color: AppColors.bgBase,
        child: BlocBuilder<CartBloc, CartState>(
          builder: (context, cartState) {
            final items = cartState is CartReady ? cartState.items : <SaleItem>[];
            final total = cartState is CartReady ? cartState.total : 0;
            final isEmpty = items.isEmpty;

            return Column(
              children: [
                _buildHeader(context, items.length),
                const Divider(height: 1),
                Expanded(child: isEmpty ? const _CartEmptyState() : _buildItemsList(context, items)),
                const Divider(height: 1),
                _buildTotalBand(total),
                const Divider(height: 1),
                _buildFooter(context, isEmpty),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
      child: Row(
        children: [
          Text(AppTexts.saleCart, style: AppTextStyles.h2),
          const SizedBox(width: AppSpacing.sm),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: count > 0
                ? Container(
                    key: ValueKey(count),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.accentSoft,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(
                      '$count',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.accent),
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey(0)),
          ),
          const Spacer(),
          if (count > 0)
            AppTableAction(
              icon: Icons.delete_sweep_outlined,
              hoverColor: AppColors.danger,
              tooltip: AppTexts.delete,
              onTap: () => context.read<CartBloc>().add(const CartCleared()),
            ),
        ],
      ),
    );
  }

  Widget _buildItemsList(BuildContext context, List<SaleItem> items) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, productState) {
        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          itemCount: items.length,
          separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.divider),
          itemBuilder: (_, i) => _CartItemRow(
            item: items[i],
            maxQuantity: _stockFor(items[i].productId, productState),
            onRemove: () => context.read<CartBloc>().add(RemoveFromCartRequested(items[i].productId)),
            onQuantityChanged: (q) =>
                context.read<CartBloc>().add(CartQuantityUpdated(productId: items[i].productId, quantity: q)),
            onReductionChanged: (r) =>
                context.read<CartBloc>().add(CartReductionUpdated(productId: items[i].productId, reduction: r)),
          ),
        );
      },
    );
  }

  Widget _buildTotalBand(int total) {
    return Container(
      color: AppColors.bgElevated,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(AppTexts.saleTotal.toUpperCase(), style: AppTextStyles.overline),
          Text(
            Convert.numberToDisplay(total),
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: total > 0 ? AppColors.textPrimary : AppColors.textMuted,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, bool isEmpty) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CreditToggle(isCredit: _isCredit, onToggled: _onCreditToggled),
          const SizedBox(height: AppSpacing.sm),
          if (!_isCredit) ...[
            Text(AppTexts.salePaymentMethod, style: AppTextStyles.inputLabel),
            const SizedBox(height: AppSpacing.sm),
            _PaymentGrid(selected: _method, onChanged: _onMethodChanged),
          ] else ...[
            _ClientPicker(selected: _selectedClient, onSelected: (c) => setState(() => _selectedClient = c)),
          ],
          const SizedBox(height: AppSpacing.md),
          _buildConfirmButton(context, isEmpty),
        ],
      ),
    );
  }

  Widget _buildConfirmButton(BuildContext context, bool isEmpty) {
    return BlocBuilder<SaleBloc, SaleState>(
      builder: (context, saleState) {
        final isProcessing = saleState is SaleProcessing;
        final canConfirm = !isEmpty && !isProcessing && (_isCredit ? _selectedClient != null : _method != null);

        return SizedBox(
          height: 44,
          child: FilledButton(
            onPressed: canConfirm ? () => _onConfirm(context) : null,
            style: FilledButton.styleFrom(
              backgroundColor: canConfirm ? _accentColor : null,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
            ),
            child: isProcessing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_rounded, size: 16),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        _isCredit ? AppTexts.saleCredit : AppTexts.saleConfirm,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  void _onConfirm(BuildContext context) {
    final cartState = context.read<CartBloc>().state;
    if (cartState is! CartReady || cartState.isEmpty) return;

    final saleId = const Uuid().v4();
    final items = cartState.items
        .map(
          (dto) => SaleItem(
            id: const Uuid().v4(),
            saleId: saleId,
            productId: dto.productId,
            productName: dto.productName,
            quantity: dto.quantity,
            unitPrice: dto.unitPrice,
            reduction: dto.reduction,
          ),
        )
        .toList();

    final sale = Sale(
      id: saleId,
      type: _isCredit ? SaleType.credit : SaleType.sale,
      status: _isCredit ? SaleStatus.deferred : SaleStatus.completed,
      total: cartState.total,
      createdAt: DateTime.now(),
      paymentMethod: _isCredit ? null : _method,
      clientId: _selectedClient?.id,
      items: items,
    );

    context.read<SaleBloc>().add(CreateSaleRequested(sale));
  }

  static int? _stockFor(String productId, ProductState state) {
    if (state is! ProductLoaded) return null;
    try {
      return state.products.firstWhere((p) => p.id == productId).quantity;
    } catch (_) {
      return null;
    }
  }
}

// ─────────────────────────────────────────────
//  CART ITEM ROW
// ─────────────────────────────────────────────

class _CartItemRow extends StatefulWidget {
  const _CartItemRow({
    Key? key,
    required this.item,
    this.maxQuantity,
    required this.onRemove,
    required this.onQuantityChanged,
    required this.onReductionChanged,
  }) : super(key: key);

  final SaleItem item;
  final int? maxQuantity;
  final VoidCallback onRemove;
  final ValueChanged<int> onQuantityChanged;
  final ValueChanged<int> onReductionChanged;

  @override
  State<_CartItemRow> createState() => _CartItemRowState();
}

class _CartItemRowState extends State<_CartItemRow> {
  @override
  Widget build(BuildContext context) {
    final canIncrease = widget.maxQuantity == null || widget.item.quantity < widget.maxQuantity!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.xl),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.item.productName, style: AppTextStyles.body, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('${Convert.numberToDisplay(widget.item.unitPrice)} / unité', style: AppTextStyles.bodySm),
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
          ),
          SizedBox(
            width: 96,
            child: Text(
              Convert.numberToDisplay(widget.item.subtotal),
              style: const TextStyle(
                fontFamily: 'JetBrainsMono',
                fontSize: 17,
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
    required this.onChanged,
  });

  final String productId;
  final int reduction;
  final int maxReduction;
  final ValueChanged<int> onChanged;

  @override
  State<_ReductionButton> createState() => _ReductionButtonState();
}

class _ReductionButtonState extends State<_ReductionButton> {
  void _openDialog(BuildContext context) {
    final controller = TextEditingController(text: widget.reduction > 0 ? '${widget.reduction}' : '');

    showDialog<void>(
      context: context,
      builder: (dialogCtx) => _ReductionDialog(
        controller: controller,
        maxReduction: widget.maxReduction,
        onConfirm: (val) => widget.onChanged(val),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasReduction = widget.reduction > 0;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _openDialog(context),
        child: SizedBox(
          width: 68,
          child: Text(
            hasReduction ? '-${Convert.numberToDisplay(widget.reduction)}' : '—',
            style: hasReduction
                ? AppTextStyles.amountXs.copyWith(color: AppColors.warning)
                : AppTextStyles.amountXs.copyWith(color: AppColors.textMuted),
            textAlign: TextAlign.right,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  REDUCTION DIALOG
// ─────────────────────────────────────────────

class _MaxValueFormatter extends TextInputFormatter {
  const _MaxValueFormatter(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue next) {
    if (next.text.isEmpty) return next;
    final val = int.tryParse(next.text);
    if (val == null || val > max) return old;
    return next;
  }
}

class _ReductionDialog extends StatefulWidget {
  const _ReductionDialog({required this.controller, required this.maxReduction, required this.onConfirm});

  final TextEditingController controller;
  final int maxReduction;
  final ValueChanged<int> onConfirm;

  @override
  State<_ReductionDialog> createState() => _ReductionDialogState();
}

class _ReductionDialogState extends State<_ReductionDialog> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  void _confirm() {
    final val = int.tryParse(widget.controller.text.trim()) ?? 0;
    widget.onConfirm(val < 0 ? 0 : val);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      title: Text(AppTexts.saleDiscount, style: AppTextStyles.h2),
      content: SizedBox(
        width: 260,
        child: TextField(
          controller: widget.controller,
          focusNode: _focusNode,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, _MaxValueFormatter(widget.maxReduction)],
          style: AppTextStyles.amount,
          onSubmitted: (_) => _confirm(),
          decoration: InputDecoration(
            hintText: '0',
            hintStyle: AppTextStyles.amount.copyWith(color: AppColors.textMuted),
            suffixText: AppTexts.currency,
            suffixStyle: AppTextStyles.bodySm,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text(AppTexts.cancel)),
        FilledButton(onPressed: _confirm, child: const Text(AppTexts.confirm)),
      ],
    );
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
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
    return Container(
      height: 36,
      decoration: BoxDecoration(
        border: Border.all(color: _editing ? AppColors.accent : AppColors.border, width: _editing ? 1.5 : 1),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QtyButton(icon: Icons.remove_rounded, onTap: widget.onDecrease),
          if (_editing)
            SizedBox(
              width: 48,
              child: TextField(
                controller: _ctrl,
                focusNode: _focus,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: const TextStyle(fontFamily: 'JetBrainsMono', fontSize: 15, fontWeight: FontWeight.w600),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                onSubmitted: (_) => _commit(),
              ),
            )
          else
            MouseRegion(
              cursor: SystemMouseCursors.text,
              child: GestureDetector(
                onTap: _startEditing,
                child: SizedBox(
                  width: 34,
                  child: Text(
                    '${widget.quantity}',
                    style: const TextStyle(fontFamily: 'JetBrainsMono', fontSize: 15, fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                  ),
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
    final enabled = onTap != null;
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(icon, size: 16, color: enabled ? AppColors.textSecondary : AppColors.textMuted),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CLIENT PICKER
// ─────────────────────────────────────────────

class _ClientPicker extends StatefulWidget {
  const _ClientPicker({required this.selected, required this.onSelected});

  final Client? selected;
  final ValueChanged<Client> onSelected;

  @override
  State<_ClientPicker> createState() => _ClientPickerState();
}

class _ClientPickerState extends State<_ClientPicker> {
  bool _hovered = false;

  void _open() {
    showDialog<Client>(context: context, builder: (_) => const _ClientPickerDialog()).then((client) {
      if (client != null) widget.onSelected(client);
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasClient = widget.selected != null;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: _open,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.bgHover : AppColors.bgElevated,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: hasClient ? AppColors.warning : AppColors.border, width: hasClient ? 1.5 : 1),
          ),
          child: Row(
            children: [
              Icon(
                hasClient ? Icons.person_rounded : Icons.person_add_outlined,
                size: 16,
                color: hasClient ? AppColors.warning : AppColors.textMuted,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  hasClient ? widget.selected!.name : AppTexts.clientSelect,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: hasClient ? FontWeight.w500 : FontWeight.w400,
                    color: hasClient ? AppColors.textPrimary : AppColors.textMuted,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (widget.selected?.phone != null) ...[
                Text(widget.selected!.phone!, style: AppTextStyles.caption),
                const SizedBox(width: AppSpacing.xs),
              ],
              Icon(Icons.expand_more_rounded, size: 16, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CLIENT PICKER DIALOG
// ─────────────────────────────────────────────

class _ClientPickerDialog extends StatefulWidget {
  const _ClientPickerDialog();

  @override
  State<_ClientPickerDialog> createState() => _ClientPickerDialogState();
}

class _ClientPickerDialogState extends State<_ClientPickerDialog> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: SizedBox(
        width: 400,
        height: 480,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xl, AppSpacing.xl, AppSpacing.md),
              child: Text(AppTexts.clientSelect, style: AppTextStyles.h2),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: TextField(
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Rechercher…',
                  prefixIcon: const Icon(Icons.search_rounded, size: 18),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                ),
                onChanged: (v) => setState(() => _search = v.toLowerCase()),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1),
            Expanded(
              child: BlocBuilder<ClientBloc, ClientState>(
                builder: (context, state) {
                  if (state is ClientLoading || state is ClientInitial) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final clients = state is ClientLoaded ? state.clients : <Client>[];
                  final filtered = _search.isEmpty
                      ? clients
                      : clients
                            .where(
                              (c) => c.name.toLowerCase().contains(_search) || (c.phone?.contains(_search) ?? false),
                            )
                            .toList();

                  if (filtered.isEmpty) {
                    return Center(child: Text(AppTexts.noData, style: AppTextStyles.bodySm));
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.divider),
                    itemBuilder: (_, i) =>
                        _ClientTile(client: filtered[i], onTap: () => Navigator.of(context).pop(filtered[i])),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClientTile extends StatefulWidget {
  const _ClientTile({required this.client, required this.onTap});

  final Client client;
  final VoidCallback onTap;

  @override
  State<_ClientTile> createState() => _ClientTileState();
}

class _ClientTileState extends State<_ClientTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          color: _hovered ? AppColors.bgElevated : AppColors.bgSurface,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: AppColors.accentSoft, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text(
                  widget.client.name[0].toUpperCase(),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.accent),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.client.name, style: AppTextStyles.bodyMedium),
                    if (widget.client.phone != null) Text(widget.client.phone!, style: AppTextStyles.caption),
                  ],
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
//  CREDIT TOGGLE
// ─────────────────────────────────────────────

class _CreditToggle extends StatelessWidget {
  const _CreditToggle({required this.isCredit, required this.onToggled});

  final bool isCredit;
  final ValueChanged<bool> onToggled;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ToggleBtn(
          label: AppTexts.saleCaisse,
          icon: Icons.point_of_sale_outlined,
          active: !isCredit,
          onTap: () => onToggled(false),
        ),
        const SizedBox(width: AppSpacing.xs),
        _ToggleBtn(
          label: AppTexts.saleCredit,
          icon: Icons.schedule_rounded,
          active: isCredit,
          onTap: () => onToggled(true),
          activeColor: AppColors.warning,
          activeSoftColor: AppColors.warningSoft,
        ),
      ],
    );
  }
}

class _ToggleBtn extends StatefulWidget {
  const _ToggleBtn({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    this.activeColor = AppColors.accent,
    this.activeSoftColor = AppColors.accentSoft,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final Color activeColor;
  final Color activeSoftColor;

  @override
  State<_ToggleBtn> createState() => _ToggleBtnState();
}

class _ToggleBtnState extends State<_ToggleBtn> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    if (widget.active) {
      bgColor = widget.activeSoftColor;
    } else if (_hovered) {
      bgColor = AppColors.bgHover;
    } else {
      bgColor = AppColors.bgSurface;
    }

    return Expanded(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 130),
            height: 40,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(
                color: widget.active ? widget.activeColor : AppColors.border,
                width: widget.active ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, size: 14, color: widget.active ? widget.activeColor : AppColors.textMuted),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: widget.active ? FontWeight.w600 : FontWeight.w400,
                    color: widget.active ? widget.activeColor : AppColors.textSecondary,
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

// ─────────────────────────────────────────────
//  PAYMENT GRID
// ─────────────────────────────────────────────

class _PaymentGrid extends StatelessWidget {
  const _PaymentGrid({required this.selected, required this.onChanged});

  final PaymentMethod? selected;
  final ValueChanged<PaymentMethod> onChanged;

  static const _rows = [
    [
      (PaymentMethod.cash, AppTexts.saleCash, Icons.payments_outlined),
      (PaymentMethod.card, AppTexts.saleCard, Icons.credit_card_outlined),
    ],
    [
      (PaymentMethod.nita, AppTexts.saleNita, Icons.phone_android_rounded),
      (PaymentMethod.amana, AppTexts.saleAmana, Icons.phone_android_rounded),
    ],
    [(PaymentMethod.wave, AppTexts.saleWave, Icons.phone_android_rounded)],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _rows.map((row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Row(
            children: row.map((entry) {
              final (method, label, icon) = entry;
              return Expanded(
                child: Padding(
                  padding: entry == row.last ? EdgeInsets.zero : const EdgeInsets.only(right: AppSpacing.xs),
                  child: _PaymentButton(
                    method: method,
                    label: label,
                    icon: icon,
                    selected: selected == method,
                    onTap: () => onChanged(method),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}

class _PaymentButton extends StatefulWidget {
  const _PaymentButton({
    required this.method,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_PaymentButton> createState() => _PaymentButtonState();
}

class _PaymentButtonState extends State<_PaymentButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    const color = AppColors.accent;
    const softColor = AppColors.accentSoft;

    Color bgColor;
    if (widget.selected) {
      bgColor = softColor;
    } else if (_hovered) {
      bgColor = AppColors.bgHover;
    } else {
      bgColor = AppColors.bgSurface;
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 130),
          height: 44,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: widget.selected ? color : AppColors.border, width: widget.selected ? 1.5 : 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, size: 14, color: widget.selected ? color : AppColors.textMuted),
              const SizedBox(width: AppSpacing.xs),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: widget.selected ? FontWeight.w600 : FontWeight.w400,
                  color: widget.selected ? color : AppColors.textSecondary,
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
//  EMPTY STATE
// ─────────────────────────────────────────────

class _CartEmptyState extends StatelessWidget {
  const _CartEmptyState();

  @override
  Widget build(BuildContext context) {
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
              border: Border.all(color: AppColors.border),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.shopping_cart_outlined, size: 24, color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(AppTexts.saleCartEmpty, style: AppTextStyles.h3),
          const SizedBox(height: AppSpacing.xs),
          Text(AppTexts.saleCartEmptySubtitle, style: AppTextStyles.bodySm),
        ],
      ),
    );
  }
}
