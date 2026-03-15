import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/cart_data.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_form_layout.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/sale/cart/view/bloc/cart_bloc.dart';

// ─────────────────────────────────────────────
//  CART EDIT FORM
//  Formulaire de modification du panier
// ─────────────────────────────────────────────

class CartEditForm extends StatefulWidget {
  const CartEditForm({super.key, required this.cart});

  final CartData cart;

  @override
  State<CartEditForm> createState() => _CartEditFormState();
}

class _CartEditFormState extends State<CartEditForm> with NotificationMixin<CartEditForm> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _discountController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _quantityController.text = widget.cart.quantity.toString();
    _discountController.text = Convert.intToCurrency(widget.cart.discount);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseFormLayout(
      title: 'Modifier le panier',
      subtitle: widget.cart.name,
      icon: FontAwesomeIcons.cartShopping,
      width: 450,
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
          _buildQuantityField(),
          const SizedBox(height: AppSpacing.md),
          _buildDiscountField(),
        ],
      ),
    );
  }

  Widget _buildQuantityField() {
    return TextFormField(
      controller: _quantityController,
      decoration: const InputDecoration(
        labelText: 'Quantité',
        prefixIcon: Icon(FontAwesomeIcons.box, size: 16),
        hintText: '0',
      ),
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      keyboardType: const TextInputType.numberWithOptions(decimal: false),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return AppText.emptyField;
        }
        final quantity = Convert.currencyToInt(value);
        if (quantity <= 0) {
          return AppText.equalToZero;
        }
        if (quantity > widget.cart.max) {
          return 'La quantité ne peut pas dépasser le stock (${widget.cart.max})';
        }
        return null;
      },
      onChanged: (value) {
        if (value.isNotEmpty) {
          final quantity = Convert.currencyToInt(value);
          if (quantity > widget.cart.max) {
            showError('La quantité demandée dépasse le stock disponible');
            _quantityController.text = widget.cart.max.toString();
          }
        }
      },
    );
  }

  Widget _buildDiscountField() {
    return TextFormField(
      controller: _discountController,
      decoration: const InputDecoration(
        labelText: 'Réduction',
        prefixIcon: Icon(FontAwesomeIcons.percent, size: 16),
        hintText: '0 CFA',
      ),
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      keyboardType: const TextInputType.numberWithOptions(decimal: false),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return AppText.emptyField;
        }
        return null;
      },
      onChanged: (value) {
        if (value.isNotEmpty) {
          final discount = Convert.currencyToInt(value);
          final total = widget.cart.price * Convert.currencyToInt(_quantityController.text);

          if (discount > total) {
            showError('La réduction ne peut pas dépasser le total');
            _discountController.text = '0';
            return;
          }

          final formatted = Convert.intToCurrency(discount);
          if (_discountController.text != formatted) {
            _discountController.value = TextEditingValue(
              text: formatted,
              selection: TextSelection.collapsed(offset: formatted.length - 4),
            );
          }
        }
      },
    );
  }

  Widget _buildSubmitButton() {
    return BlocConsumer<CartBloc, CartState>(
      listener: (context, state) {
        if (state is CartUpdated) {
          Navigator.pop(context);
          showSuccess('Panier modifié avec succès');
        } else if (state is CartError) {
          showError(state.message);
        }
      },
      builder: (context, state) {
        _isLoading = state is CartProcessing;

        return SizedBox(
          width: double.infinity,
          child: ActionButton(
            label: _isLoading ? 'Modification...' : 'Modifier',
            icon: FontAwesomeIcons.check,
            onPressed: () {
              if (_isLoading) return;
              _submit();
            },
            variant: ActionButtonVariant.primary,
            isLoading: _isLoading,
          ),
        );
      },
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final quantity = Convert.currencyToInt(_quantityController.text);
      final discount = Convert.currencyToInt(_discountController.text);

      context.read<CartBloc>().add(CartUpdate(widget.cart.copyWith(quantity: quantity, discount: discount)));
    }
  }
}
