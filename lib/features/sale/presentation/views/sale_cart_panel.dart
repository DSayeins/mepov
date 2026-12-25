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
import 'package:mepov/cores/widgets/app_pressable.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/cores/widgets/app_table.dart';
import 'package:mepov/cores/widgets/app_error_state.dart';
import 'package:mepov/cores/widgets/app_search_field.dart';
import 'package:mepov/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/client/presentation/bloc/client_bloc.dart';
import 'package:mepov/features/client/presentation/views/client_form_dialog.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/sale/data/service/sale_ticket_settings.dart';
import 'package:mepov/features/sale/presentation/bloc/sale_bloc.dart';
import 'package:mepov/features/sale/presentation/views/sale_cash_change.dart';
import 'package:mepov/features/sale/presentation/views/sale_discount_dialog.dart';
import 'package:mepov/features/sale/presentation/views/sale_payment_parts.dart';

part 'sale_cart_controls.dart';
part 'sale_cart_item_row.dart';
part 'sale_client_picker.dart';

double _s(BuildContext context) => (MediaQuery.of(context).size.height / 720).clamp(0.8, 1.2);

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

  /// F12 valide la vente, F1 à F5 choisissent le mode de paiement, où que soit le focus dans l'écran de
  /// vente ; ignorées si une fenêtre est ouverte.
  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final method = _PaymentGrid.shortcuts[event.logicalKey];
    if (method == null && event.logicalKey != LogicalKeyboardKey.f12) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    if (method != null) return _onMethodKey(method);
    final cartState = context.read<CartBloc>().state;
    if (cartState is! CartReady) return false;
    final processing = context.read<SaleBloc>().state is SaleProcessing;
    if (!_canConfirm(isEmpty: cartState.isEmpty, total: cartState.total, isProcessing: processing)) return false;
    _onConfirm(context);
    return true;
  }

  /// Sans effet quand les boutons de mode ne sont pas affichés (crédit, plusieurs modes), ni avec Alt, Ctrl
  /// ou Maj (Alt+F4 ferme la fenêtre).
  bool _onMethodKey(PaymentMethod method) {
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isAltPressed || keyboard.isControlPressed || keyboard.isShiftPressed) return false;
    if (_mode == _SaleMode.credit || _split) return false;
    setState(() => _method = method);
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

  /// Ce qui empêche de valider, affiché au-dessus du bouton grisé ; null si rien ne manque (ou panier
  /// vide : l'état vide du panier le dit déjà).
  String? _missingReason({required bool isEmpty, required int total}) {
    if (isEmpty) return null;
    return switch (_mode) {
      _SaleMode.caisse when _split => switch (total - _splitTotal) {
        > 0 && final rest => AppTexts.saleMissingSplitRest(Convert.numberToDisplay(rest)),
        < 0 && final excess => AppTexts.saleMissingSplitExcess(Convert.numberToDisplay(-excess)),
        _ => _parts.any((p) => p.amount <= 0) ? AppTexts.saleMissingSplitAmount : null,
      },
      _SaleMode.caisse || _SaleMode.remboursement => _method == null ? AppTexts.saleMissingMethod : null,
      _SaleMode.credit => _selectedClient == null
          ? AppTexts.saleMissingClient
          : ((_downPayment?.amount ?? 0) >= total ? AppTexts.saleMissingDownPayment : null),
    };
  }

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
                      style: AppTextStyles.captionMedium.copyWith(fontWeight: FontWeight.w700, color: AppColors.accent),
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
                : (r) =>
                      context.read<CartBloc>().add(CartReductionUpdated(productId: items[i].productId, reduction: r)),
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
                key: const Key('sale-total'),
                // Chiffre principal de la caisse : nettement plus grand que les titres (24 à 36 selon l'écran).
                style: AppTextStyles.amountTotal
                    .copyWith(color: total > 0 ? AppColors.textPrimary : AppColors.textMuted)
                    .scaled(scale),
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
      padding: EdgeInsets.all(AppSpacing.md * scale),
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
          if (_missingReason(isEmpty: isEmpty, total: total) case final reason?) ...[
            Text(
              reason,
              key: const Key('sale-missing-reason'),
              style: AppTextStyles.caption.copyWith(color: AppColors.warning),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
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
                        Text(label, style: AppTextStyles.button),
                        const SizedBox(width: AppSpacing.sm),
                        // Raccourci visible sur le bouton (pas seulement dans l'info-bulle).
                        DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 1),
                            child: Text(
                              AppTexts.saleConfirmKey,
                              style: AppTextStyles.badge.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                            ),
                          ),
                        ),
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
      // Un remboursement remet du stock et sort des espèces : confirmation, même depuis F12.
      showConfirmDialog(
        context: context,
        title: AppTexts.saleConfirmRefund,
        message: AppTexts.saleRefundConfirm(Convert.numberToDisplay(cartState.total)),
        confirmLabel: AppTexts.saleConfirmRefund,
        isDanger: true,
        onConfirm: () => _createRefund(context),
      );
      return;
    }

    _createSale(context, cartState);
  }

  /// Enregistre le remboursement du panier actuel (relu : il a pu changer pendant la confirmation).
  void _createRefund(BuildContext context) {
    final cartState = context.read<CartBloc>().state;
    if (cartState is! CartReady || cartState.isEmpty) return;
    {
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
    }
  }

  void _createSale(BuildContext context, CartReady cartState) {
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
