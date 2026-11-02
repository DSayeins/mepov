import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_confirm_dialog.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/cores/widgets/app_table.dart';
import 'package:mepov/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/client/presentation/bloc/client_bloc.dart';
import 'package:mepov/features/client/presentation/views/client_form_dialog.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/sale/data/service/sale_ticket_settings.dart';
import 'package:mepov/features/sale/presentation/bloc/sale_bloc.dart';
import 'package:mepov/features/sale/presentation/views/sale_cash_change.dart';
import 'package:mepov/features/sale/presentation/views/sale_discount_dialog.dart';
import 'package:mepov/features/sale/presentation/views/sale_payment_parts.dart';

double _s(BuildContext context) =>
    (MediaQuery.of(context).size.height / 720).clamp(0.8, 1.2);

// ─────────────────────────────────────────────
//  MODE DE VENTE
// ─────────────────────────────────────────────

enum _SaleMode { caisse, credit, remboursement }

// ─────────────────────────────────────────────
//  CART PANEL
// ─────────────────────────────────────────────

class SaleCartPanel extends StatefulWidget {
  const SaleCartPanel({super.key, this.onRefundChanged});

  /// Signale l'entrée en mode remboursement ou sa sortie.
  final ValueChanged<bool>? onRefundChanged;

  @override
  State<SaleCartPanel> createState() => _SaleCartPanelState();
}

class _SaleCartPanelState extends State<SaleCartPanel> {
  _SaleMode _mode = _SaleMode.caisse;
  PaymentMethod? _method;
  Client? _selectedClient;

  // Dernier mode d'une vente au comptant : reproposé à la vente suivante (souvent Espèces).
  PaymentMethod? _lastMethod;
  bool _printTicket = false;

  // Vente en plusieurs modes : parts saisies ; crédit : acompte facultatif.
  bool _split = false;
  List<SalePaymentPart> _parts = const [];
  SalePaymentPart? _downPayment;

  // Change à chaque vente enregistrée : les champs de règlement repartent de zéro.
  int _formKey = 0;

  void _resetSettlement() {
    _split = false;
    _parts = const [];
    _downPayment = null;
  }

  int get _splitTotal => _parts.fold<int>(0, (sum, p) => sum + p.amount);

  int get _cashPart => _parts.where((p) => p.method == PaymentMethod.cash).fold<int>(0, (sum, p) => sum + p.amount);

  @override
  void initState() {
    super.initState();
    sl<SaleTicketSettings>().printAfterSale().then((value) {
      if (mounted) setState(() => _printTicket = value);
    });
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  /// F12 valide la vente, où que soit le focus dans l'écran de vente ; ignorée si une fenêtre est ouverte.
  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent || event.logicalKey != LogicalKeyboardKey.f12) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    final cartState = context.read<CartBloc>().state;
    if (cartState is! CartReady) return false;
    final processing = context.read<SaleBloc>().state is SaleProcessing;
    if (!_canConfirm(isEmpty: cartState.isEmpty, total: cartState.total, isProcessing: processing)) return false;
    _onConfirm(context);
    return true;
  }

  bool _canConfirm({required bool isEmpty, required int total, required bool isProcessing}) =>
      !isEmpty &&
      !isProcessing &&
      switch (_mode) {
        _SaleMode.caisse when _split => _splitTotal == total && _parts.every((p) => p.amount > 0),
        _SaleMode.caisse => _method != null,
        _SaleMode.credit => _selectedClient != null && (_downPayment?.amount ?? 0) < total,
        _SaleMode.remboursement => _method != null,
      };

  void _onPrintTicketChanged(bool value) {
    setState(() => _printTicket = value);
    sl<SaleTicketSettings>().setPrintAfterSale(value);
  }
  Color get _accentColor => switch (_mode) {
    _SaleMode.caisse when _method == PaymentMethod.cash => AppColors.success,
    _SaleMode.caisse => AppColors.accent,
    _SaleMode.credit => AppColors.warning,
    _SaleMode.remboursement => AppColors.danger,
  };

  void _onModeChanged(_SaleMode m) {
    setState(() {
      _mode = m;
      // Un remboursement se fait en espèces par défaut ; une vente reprend le dernier mode utilisé.
      _method = switch (m) {
        _SaleMode.remboursement => PaymentMethod.cash,
        _SaleMode.caisse => _lastMethod,
        _SaleMode.credit => null,
      };
      _selectedClient = null;
      _resetSettlement();
    });
    widget.onRefundChanged?.call(m == _SaleMode.remboursement);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SaleBloc, SaleState>(
      listener: (context, state) {
        if (state is SaleCreated) {
          setState(() {
            _mode = _SaleMode.caisse;
            _method = _lastMethod;
            _selectedClient = null;
            _resetSettlement();
            _formKey++;
          });
          widget.onRefundChanged?.call(false);
        }
      },
      child: Container(
        color: AppColors.bgBase,
        child: BlocBuilder<CartBloc, CartState>(
          builder: (context, cartState) {
            final items = cartState is CartReady ? cartState.items : <SaleItem>[];
            final total = cartState is CartReady ? cartState.total : 0;
            final subtotal = cartState is CartReady ? cartState.subtotal : 0;
            final discount = cartState is CartReady ? cartState.effectiveDiscount : 0;
            final isEmpty = items.isEmpty;

            return Column(
              children: [
                _buildHeader(context, items.length),
                const Divider(height: 1),
                Expanded(child: isEmpty ? const _CartEmptyState() : _buildItemsList(context, items)),
                const Divider(height: 1),
                _buildTotalBand(context, total: total, subtotal: subtotal, discount: discount),
                const Divider(height: 1),
                _buildFooter(context, isEmpty, total),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int count) {
    final scale = _s(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: 8 * scale),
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
              tooltip: AppTexts.saleCartClear,
              onTap: () => showConfirmDialog(
                context: context,
                title: AppTexts.saleCartClear,
                message: AppTexts.saleCartClearConfirm,
                confirmLabel: AppTexts.saleCartClear,
                isDanger: true,
                onConfirm: () => context.read<CartBloc>().add(const CartCleared()),
              ),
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
            maxQuantity: _mode == _SaleMode.remboursement ? null : _stockFor(items[i].productId, productState),
            onRemove: () => context.read<CartBloc>().add(RemoveFromCartRequested(items[i].productId)),
            onQuantityChanged: (q) =>
                context.read<CartBloc>().add(CartQuantityUpdated(productId: items[i].productId, quantity: q)),
            onReductionChanged: items[i].hasPromotion
                ? null
                : (r) => context.read<CartBloc>().add(CartReductionUpdated(productId: items[i].productId, reduction: r)),
          ),
        );
      },
    );
  }

  Widget _buildTotalBand(BuildContext context, {required int total, required int subtotal, required int discount}) {
    final scale = _s(context);
    Widget detail(String label, String amount) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodySm),
        Text(amount, style: AppTextStyles.amountXs),
      ],
    );
    return Container(
      color: AppColors.bgElevated,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: 10 * scale),
      child: Column(
        children: [
          if (discount > 0) ...[
            detail(AppTexts.saleSubtotal, Convert.numberToDisplay(subtotal)),
            detail(AppTexts.saleGlobalDiscount, '-${Convert.numberToDisplay(discount)}'),
            const SizedBox(height: AppSpacing.xs),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppTexts.saleTotal.toUpperCase(), style: AppTextStyles.overline),
              const Spacer(),
              // Remise globale de la vente : en montant ou en pourcentage du sous-total.
              if (subtotal > 0)
                TextButton.icon(
                  onPressed: () => showSaleDiscountDialog(
                    context: context,
                    title: AppTexts.saleGlobalDiscount,
                    base: subtotal,
                    current: discount,
                    onConfirm: (amount) => context.read<CartBloc>().add(CartDiscountUpdated(amount)),
                  ),
                  icon: const Icon(Icons.local_offer_outlined, size: 14),
                  label: const Text(AppTexts.saleGlobalDiscount),
                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                Convert.numberToDisplay(total),
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamilyMono,
                  fontSize: 20 * scale,
                  fontWeight: FontWeight.w700,
                  color: total > 0 ? AppColors.textPrimary : AppColors.textMuted,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, bool isEmpty, int total) {
    final scale = _s(context);
    return Padding(
      padding: EdgeInsets.all(12 * scale),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SaleModeToggle(mode: _mode, onChanged: _onModeChanged),
          const SizedBox(height: AppSpacing.sm),
          if (_mode == _SaleMode.caisse || _mode == _SaleMode.remboursement) ...[
            Row(
              children: [
                Text(AppTexts.salePaymentMethod, style: AppTextStyles.inputLabel),
                const Spacer(),
                if (_mode == _SaleMode.caisse)
                  TextButton(
                    onPressed: () => setState(() {
                      _split = !_split;
                      _parts = const [];
                      _method = null;
                    }),
                    style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                    child: Text(_split ? AppTexts.saleSinglePayment : AppTexts.saleSplitPayment),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            if (_split)
              SaleSplitPayment(
                key: ValueKey('split-$_formKey'),
                total: total,
                onChanged: (parts) => setState(() => _parts = parts),
              )
            else
              _PaymentGrid(selected: _method, onChanged: (m) => setState(() => _method = m)),
            // Vente en espèces (ou part en espèces) : retiré à la vente suivante (panier vidé), donc remis à zéro.
            if (_mode == _SaleMode.caisse && !isEmpty && (_split ? _cashPart > 0 : _method == PaymentMethod.cash)) ...[
              const SizedBox(height: AppSpacing.sm),
              SaleCashChange(total: _split ? _cashPart : total),
            ],
          ] else if (_mode == _SaleMode.credit) ...[
            _ClientPicker(selected: _selectedClient, onSelected: (c) => setState(() => _selectedClient = c)),
            const SizedBox(height: AppSpacing.sm),
            SaleDownPayment(
              key: ValueKey('down-$_formKey'),
              total: total,
              onChanged: (part) => setState(() => _downPayment = part),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          _PrintTicketToggle(value: _printTicket, onChanged: _onPrintTicketChanged),
          const SizedBox(height: AppSpacing.xs),
          _buildConfirmButton(context, isEmpty, total),
        ],
      ),
    );
  }

  Widget _buildConfirmButton(BuildContext context, bool isEmpty, int total) {
    return BlocBuilder<SaleBloc, SaleState>(
      builder: (context, saleState) {
        final isProcessing = saleState is SaleProcessing;
        final canConfirm = _canConfirm(isEmpty: isEmpty, total: total, isProcessing: isProcessing);

        final label = switch (_mode) {
          _SaleMode.caisse => AppTexts.saleConfirm,
          _SaleMode.credit => AppTexts.saleCredit,
          _SaleMode.remboursement => AppTexts.saleConfirmRefund,
        };

        final scale = _s(context);
        return SizedBox(
          height: 40 * scale,
          child: Tooltip(
            message: AppTexts.saleConfirmShortcut,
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
                        Icon(_mode == _SaleMode.remboursement ? Icons.undo_rounded : Icons.check_rounded, size: 16),
                        const SizedBox(width: AppSpacing.xs),
                        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  void _onConfirm(BuildContext context) {
    final cartState = context.read<CartBloc>().state;
    if (cartState is! CartReady || cartState.isEmpty) return;

    if (_mode == _SaleMode.remboursement) {
      final now = DateTime.now();
      final saleId = const Uuid().v4();
      final refundItems = cartState.items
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

      // Enregistrement dans l'historique + restauration du stock
      context.read<SaleBloc>().add(
        CreateSaleRequested(
          Sale(
            id: saleId,
            type: SaleType.refund,
            status: SaleStatus.completed,
            total: cartState.total,
            createdAt: now,
            paymentMethod: _method,
            items: refundItems,
          ),
          printTicket: _printTicket,
        ),
      );
      // Panier vidé et message affichés à la réception de SaleCreated (SaleScreen).
      return;
    }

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

    final now = DateTime.now();
    Payment toPayment(SalePaymentPart part) =>
        Payment(id: '', saleId: saleId, amount: part.amount, paymentMethod: part.method, createdAt: now);

    // Plusieurs modes : un paiement par part ; le mode de la vente n'est renseigné que s'il est unique.
    // Crédit : l'acompte éventuel. Un seul mode : le datasource crée le paiement.
    final payments = switch (_mode) {
      _SaleMode.credit => [?_downPayment].map(toPayment).toList(),
      _ when _split => _parts.map(toPayment).toList(),
      _ => null,
    };
    final splitMethods = _parts.map((p) => p.method).toSet();
    final method = switch (_mode) {
      _SaleMode.credit => null,
      _ when _split => splitMethods.length == 1 ? splitMethods.single : null,
      _ => _method,
    };

    final sale = Sale(
      id: saleId,
      type: _mode == _SaleMode.credit ? SaleType.credit : SaleType.sale,
      status: _mode == _SaleMode.credit ? SaleStatus.deferred : SaleStatus.completed,
      total: cartState.total,
      discount: cartState.effectiveDiscount,
      createdAt: now,
      paymentMethod: method,
      payments: payments,
      clientId: _selectedClient?.id,
      client: _selectedClient,
      items: items,
    );

    if (_mode == _SaleMode.caisse && !_split) _lastMethod = _method;
    context.read<SaleBloc>().add(CreateSaleRequested(sale, printTicket: _printTicket));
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
//  PRINT TICKET TOGGLE
// ─────────────────────────────────────────────

/// Case « Imprimer le ticket » : la fenêtre d'impression s'ouvre après chaque vente.
class _PrintTicketToggle extends StatelessWidget {
  const _PrintTicketToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: AppRadius.small,
      child: Row(
        children: [
          Checkbox(
            value: value,
            onChanged: (v) => onChanged(v ?? false),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          const Icon(Icons.print_outlined, size: 16, color: AppColors.textMuted),
          const SizedBox(width: AppSpacing.xs),
          Text(AppTexts.saleTicketPrint, style: AppTextStyles.bodySm),
        ],
      ),
    );
  }
}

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
                Text(widget.item.productName,
                    style: TextStyle(fontSize: 13 * scale, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                    overflow: TextOverflow.ellipsis),
                SizedBox(height: scale),
                Text(AppTexts.saleUnitPrice(Convert.numberToDisplay(widget.item.unitPrice)),
                    style: TextStyle(fontSize: 11 * scale, color: AppColors.textMuted)),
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
                style: TextStyle(fontFamily: AppTextStyles.fontFamilyMono, fontSize: 12 * scale, fontWeight: FontWeight.w600),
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
                  style: TextStyle(fontFamily: AppTextStyles.fontFamilyMono, fontSize: 12 * scale, fontWeight: FontWeight.w600),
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

// ─────────────────────────────────────────────
//  SALE MODE TOGGLE
// ─────────────────────────────────────────────

class _SaleModeToggle extends StatelessWidget {
  const _SaleModeToggle({required this.mode, required this.onChanged});

  final _SaleMode mode;
  final ValueChanged<_SaleMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ToggleBtn(
          label: AppTexts.saleCaisse,
          icon: Icons.point_of_sale_outlined,
          active: mode == _SaleMode.caisse,
          onTap: () => onChanged(_SaleMode.caisse),
        ),
        const SizedBox(width: AppSpacing.xs),
        _ToggleBtn(
          label: AppTexts.saleCredit,
          icon: Icons.schedule_rounded,
          active: mode == _SaleMode.credit,
          onTap: () => onChanged(_SaleMode.credit),
          activeColor: AppColors.warning,
          activeSoftColor: AppColors.warningSoft,
        ),
        const SizedBox(width: AppSpacing.xs),
        _ToggleBtn(
          label: AppTexts.saleRefund,
          icon: Icons.undo_rounded,
          active: mode == _SaleMode.remboursement,
          onTap: () => onChanged(_SaleMode.remboursement),
          activeColor: AppColors.danger,
          activeSoftColor: AppColors.dangerSoft,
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
    final scale = _s(context);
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
        child: _Pressable(
          onTap: widget.onTap,
          builder: (focused) => AnimatedContainer(
            duration: const Duration(milliseconds: 130),
            height: 32 * scale,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(
                color: focused ? AppColors.accent : (widget.active ? widget.activeColor : AppColors.border),
                width: widget.active || focused ? 1.5 : 1,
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
      child: _Pressable(
        onTap: _open,
        builder: (focused) => AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 36 * _s(context),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.bgHover : AppColors.bgElevated,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(
              color: focused ? AppColors.accent : (hasClient ? AppColors.warning : AppColors.border),
              width: hasClient || focused ? 1.5 : 1,
            ),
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

  // Client créé depuis cette fenêtre, sélectionné une fois son enregistrement confirmé.
  Client? _created;

  Future<void> _createClient() async {
    final client = await ClientFormDialog.show(context);
    if (client != null) setState(() => _created = client);
  }

  void _onClientState(BuildContext context, ClientState state) {
    final created = _created;
    if (created == null) return;
    if (state is ClientOperationSuccess) {
      context.read<ClientBloc>().add(const LoadClientsRequested());
      Navigator.of(context).pop(created);
    } else if (state is ClientFailure) {
      setState(() => _created = null);
      context.showSnackBar(state.message, type: SnackBarType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClientBloc, ClientState>(
      listener: _onClientState,
      child: _buildDialog(context),
    );
  }

  Widget _buildDialog(BuildContext context) {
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
              child: Row(
                children: [
                  Expanded(child: Text(AppTexts.clientSelect, style: AppTextStyles.h2)),
                  TextButton.icon(
                    onPressed: _created == null ? _createClient : null,
                    icon: const Icon(Icons.person_add_alt_1_outlined, size: 16),
                    label: const Text(AppTexts.clientNew),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: TextField(
                autofocus: true,
                decoration: InputDecoration(
                  hintText: AppTexts.search,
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
      child: _Pressable(
        onTap: widget.onTap,
        builder: (focused) => AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          color: _hovered || focused ? AppColors.bgElevated : AppColors.bgSurface,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: AppColors.accentSoft, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text(
                  widget.client.initial,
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
    final scale = _s(context);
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
      child: _Pressable(
        onTap: widget.onTap,
        builder: (focused) => AnimatedContainer(
          duration: const Duration(milliseconds: 130),
          height: 36 * scale,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(
              color: widget.selected || focused ? color : AppColors.border,
              width: widget.selected || focused ? 1.5 : 1,
            ),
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
//  PRESSABLE
// ─────────────────────────────────────────────

/// Zone cliquable accessible au clavier : Tab pour le focus, Entrée ou Espace pour activer.
/// [builder] reçoit l'état de focus pour le mettre en évidence. Désactivée si [onTap] est null.
class _Pressable extends StatefulWidget {
  const _Pressable({required this.onTap, required this.builder, this.cursor = SystemMouseCursors.click});

  final VoidCallback? onTap;
  final Widget Function(bool focused) builder;
  final MouseCursor cursor;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    return FocusableActionDetector(
      enabled: onTap != null,
      mouseCursor: onTap != null ? widget.cursor : MouseCursor.defer,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => onTap?.call())},
      child: GestureDetector(onTap: onTap, child: widget.builder(_focused)),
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
