import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/cart_data.dart';
import 'package:mepov/cores/services/receipt_service.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_form_layout.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/sale/cart/view/bloc/cart_bloc.dart';
import 'package:mepov/features/sale/home/view/bloc/sale_bloc.dart';
import 'package:mepov/features/sale/product/view/bloc/sale_product_bloc.dart';

// ─────────────────────────────────────────────
//  TRANSACTION SALE FORM
//  Formulaire de vente au comptant avec rendu monnaie
// ─────────────────────────────────────────────

class TransactionSaleForm extends StatefulWidget {
  const TransactionSaleForm({super.key, required this.amount});

  final int amount;

  @override
  State<TransactionSaleForm> createState() => _TransactionSaleFormState();
}

class _TransactionSaleFormState extends State<TransactionSaleForm>
    with NotificationMixin<TransactionSaleForm> {
  final _formKey = GlobalKey<FormState>();
  final _receivedController = TextEditingController();

  final _paymentMethods = ['espèce', 'nita', 'amanata'];
  String _selectedPaymentMethod = 'espèce';
  bool _printReceipt = true;

  int get _received => int.tryParse(_receivedController.text.trim()) ?? 0;
  int get _change => _received - widget.amount;
  bool get _isCash => _selectedPaymentMethod == 'espèce';
  bool get _changeOk => !_isCash || _received >= widget.amount;

  @override
  void dispose() {
    _receivedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseFormLayout(
      title: 'Vente au comptant',
      subtitle: 'Finaliser la transaction',
      icon: FontAwesomeIcons.moneyBillTransfer,
      width: 460,
      actions: [_buildSubmitButton()],
      child: _buildForm(),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Montant à encaisser ──────────────
          _AmountDisplay(
            label: 'Montant à encaisser',
            value: Convert.intToCurrency(widget.amount),
            color: AppColors.accent,
            icon: FontAwesomeIcons.sackDollar,
          ),
          const SizedBox(height: AppSpacing.md),

          // ── Méthode de paiement ──────────────
          DropdownButtonFormField<String>(
            initialValue: _selectedPaymentMethod,
            decoration: const InputDecoration(
              labelText: 'Méthode de paiement',
              prefixIcon: Icon(FontAwesomeIcons.creditCard, size: 14),
            ),
            items: _paymentMethods
                .map((m) => DropdownMenuItem(
                      value: m,
                      child: Text(
                        m,
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ))
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedPaymentMethod = value;
                  if (!_isCash) _receivedController.clear();
                });
              }
            },
            validator: (v) => v == null || v.isEmpty ? AppText.emptyField : null,
          ),

          // ── Montant reçu (espèce uniquement) ─
          if (_isCash) ...[
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _receivedController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Montant reçu',
                hintText: '0',
                prefixIcon: Icon(FontAwesomeIcons.moneyBill, size: 14),
              ),
              onChanged: (_) => setState(() {}),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Saisissez le montant reçu';
                if (_received < widget.amount) {
                  return 'Montant insuffisant (manque ${Convert.intToCurrency(widget.amount - _received)})';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // ── Rendu monnaie ────────────────────
            _ChangeDisplay(change: _change, received: _received, due: widget.amount),
          ],

          const SizedBox(height: AppSpacing.md),

          // ── Toggle impression reçu ───────────
          _PrintToggle(
            value: _printReceipt,
            onChanged: (v) => setState(() => _printReceipt = v),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return BlocConsumer<SaleBloc, SaleState>(
      listener: (context, state) {
        if (state is SaleCompleted) {
          // Capturer le panier avant de le vider
          final cartState = context.read<CartBloc>().state;
          final List<CartData> items =
              cartState is CartUpdated ? cartState.carts : [];

          Navigator.pop(context);
          context.read<CartBloc>().add(const CartEmpty());
          context.read<SaleProductBloc>().add(const SaleProductInit());
          showSuccess('Vente enregistrée avec succès');

          // Impression du reçu (si activé)
          if (_printReceipt) {
            ReceiptService.printReceipt(
              items: items,
              net: widget.amount,
              paymentMethod: _selectedPaymentMethod,
              date: DateTime.now(),
              received: _isCash && _received > 0 ? _received : null,
              change: _isCash && _received > 0 ? _change : null,
            );
          }
        } else if (state is SaleError) {
          showError(state.message);
        }
      },
      builder: (context, state) {
        final isLoading = state is SaleProcessing;
        return SizedBox(
          width: double.infinity,
          child: ActionButton(
            label: isLoading ? 'Enregistrement...' : 'Enregistrer la vente',
            icon: FontAwesomeIcons.check,
            onPressed: () {
              if (isLoading) return;
              _submit();
            },
            variant: ActionButtonVariant.success,
            isLoading: isLoading,
          ),
        );
      },
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate() && _changeOk) {
      context.read<SaleBloc>().add(
            SaleCashSale(
              net: widget.amount,
              transactionType: 'vente',
              paymentMethod: _selectedPaymentMethod,
            ),
          );
    }
  }
}

// ─────────────────────────────────────────────
//  PRINT TOGGLE
// ─────────────────────────────────────────────

class _PrintToggle extends StatelessWidget {
  const _PrintToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
          decoration: BoxDecoration(
            color: value ? AppColors.accentSoft : AppColors.bgElevated,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(
              color: value ? AppColors.accent.withValues(alpha: 0.35) : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(
                FontAwesomeIcons.print,
                size: 13,
                color: value ? AppColors.accent : AppColors.textMuted,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'Imprimer le reçu',
                  style: AppTextStyles.body.copyWith(
                    color: value ? AppColors.accent : AppColors.textSecondary,
                  ),
                ),
              ),
              Switch(
                value: value,
                onChanged: onChanged,
                activeColor: AppColors.accent,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  AMOUNT DISPLAY
// ─────────────────────────────────────────────

class _AmountDisplay extends StatelessWidget {
  const _AmountDisplay({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
        child: Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.label.copyWith(color: color),
              ),
            ),
            Text(
              value,
              style: AppTextStyles.amount.copyWith(color: color, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CHANGE DISPLAY
// ─────────────────────────────────────────────

class _ChangeDisplay extends StatelessWidget {
  const _ChangeDisplay({
    required this.change,
    required this.received,
    required this.due,
  });

  final int change;
  final int received;
  final int due;

  @override
  Widget build(BuildContext context) {
    if (received == 0) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.bgElevated,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
          child: Row(
            children: [
              const Icon(FontAwesomeIcons.arrowsRotate, size: 13, color: AppColors.textMuted),
              const SizedBox(width: AppSpacing.md),
              Text('Rendu monnaie', style: AppTextStyles.label),
              const Spacer(),
              Text('—', style: AppTextStyles.amountSmall),
            ],
          ),
        ),
      );
    }

    final isValid = change >= 0;
    final color = isValid ? AppColors.success : AppColors.danger;
    final icon = isValid ? FontAwesomeIcons.arrowTrendDown : FontAwesomeIcons.triangleExclamation;
    final label = isValid ? 'Rendu monnaie' : 'Manque';
    final displayAmount = isValid ? change : (due - received);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
        child: Row(
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: AppSpacing.md),
            Text(label, style: AppTextStyles.label.copyWith(color: color)),
            const Spacer(),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.3),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: Text(
                Convert.intToCurrency(displayAmount),
                key: ValueKey(displayAmount),
                style: AppTextStyles.amount.copyWith(color: color, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
