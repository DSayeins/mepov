import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/cart_data.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_form_layout.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/sale/cart/view/bloc/cart_bloc.dart';

// ─────────────────────────────────────────────
//  CART ADD FORM
//  Formulaire d'ajout au panier
// ─────────────────────────────────────────────

class CartAddForm extends StatefulWidget {
  const CartAddForm({super.key, required this.product});

  final Product product;

  @override
  State<CartAddForm> createState() => _CartAddFormState();
}

class _CartAddFormState extends State<CartAddForm> with NotificationMixin<CartAddForm> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController(text: '1');
  final _discountController = TextEditingController(text: '0');

  @override
  void dispose() {
    _quantityController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseFormLayout(
      title: 'Ajouter au panier',
      subtitle: widget.product.name,
      icon: FontAwesomeIcons.cartPlus,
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
          _buildProductInfo(),
          const SizedBox(height: AppSpacing.md),
          _buildQuantityField(),
          const SizedBox(height: AppSpacing.md),
          _buildDiscountField(),
        ],
      ),
    );
  }

  Widget _buildProductInfo() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(child: _buildInfoRow('Prix', Convert.intToCurrency(widget.product.price))),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: _buildInfoRow('Stock', '${widget.product.quantity}')),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildQuantityField() {
    return TextFormField(
      controller: _quantityController,
      decoration: const InputDecoration(
        labelText: 'Quantité',
        prefixIcon: Icon(FontAwesomeIcons.box, size: 16),
        hintText: '1',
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
        if (quantity > widget.product.quantity) {
          return 'La quantité ne peut pas dépasser le stock (${widget.product.quantity})';
        }
        return null;
      },
      onChanged: (value) {
        if (value.isNotEmpty) {
          final quantity = Convert.currencyToInt(value);
          if (quantity > widget.product.quantity) {
            showError('La quantité demandée dépasse le stock disponible');
            _quantityController.text = widget.product.quantity.toString();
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
          final quantity = Convert.currencyToInt(_quantityController.text);
          final total = widget.product.price * quantity;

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
          showSuccess('Produit ajouté au panier');
        } else if (state is CartError) {
          showError(state.message);
        }
      },
      builder: (context, state) {
        final isLoading = state is CartProcessing;

        return SizedBox(
          width: double.infinity,
          child: ActionButton(
            label: isLoading ? 'Ajout...' : 'Ajouter',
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
    if (_formKey.currentState!.validate()) {
      final quantity = Convert.currencyToInt(_quantityController.text);
      final discount = Convert.currencyToInt(_discountController.text);

      context.read<CartBloc>().add(
        CartAdd(
          CartData(
            productId: widget.product.id,
            name: widget.product.name,
            description: widget.product.description,
            quantity: quantity,
            price: widget.product.price,
            max: widget.product.quantity,
            discount: discount,
          ),
          widget.product.quantity,
        ),
      );
    }
  }
}
