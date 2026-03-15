import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_form_layout.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/sale/cart/view/bloc/cart_bloc.dart';
import 'package:mepov/features/sale/home/view/bloc/sale_bloc.dart';
import 'package:mepov/features/sale/product/view/bloc/sale_product_bloc.dart';

// ─────────────────────────────────────────────
//  TRANSACTION REFUND FORM
//  Formulaire de remboursement
// ─────────────────────────────────────────────

class TransactionRefundForm extends StatefulWidget {
  const TransactionRefundForm({super.key, required this.amount});

  final int amount;

  @override
  State<TransactionRefundForm> createState() => _TransactionRefundFormState();
}

class _TransactionRefundFormState extends State<TransactionRefundForm> with NotificationMixin<TransactionRefundForm> {
  final _formKey = GlobalKey<FormState>();
  final _discountController = TextEditingController();
  final _netController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _netController.text = Convert.intToCurrency(widget.amount);
  }

  @override
  void dispose() {
    _discountController.dispose();
    _netController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseFormLayout(
      title: 'Remboursement',
      subtitle: 'Traiter un remboursement',
      icon: FontAwesomeIcons.rotateLeft,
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
          _buildBrutField(),
          const SizedBox(height: AppSpacing.md),
          _buildDiscountField(),
          const SizedBox(height: AppSpacing.md),
          _buildNetField(),
          const SizedBox(height: AppSpacing.md),
          _buildDescriptionField(),
        ],
      ),
    );
  }

  Widget _buildBrutField() {
    return TextFormField(
      initialValue: Convert.intToCurrency(widget.amount),
      decoration: const InputDecoration(
        labelText: 'Montant brut',
        prefixIcon: Icon(FontAwesomeIcons.sackDollar, size: 16),
        filled: true,
        fillColor: AppColors.bgElevated,
      ),
      readOnly: true,
      enabled: false,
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
      keyboardType: const TextInputType.numberWithOptions(decimal: false),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return AppText.emptyField;
        }
        final discount = Convert.currencyToInt(value);
        if (discount > widget.amount) {
          return 'La réduction ne peut pas dépasser le montant brut';
        }
        return null;
      },
      onChanged: (value) {
        if (value.isNotEmpty) {
          final discount = Convert.currencyToInt(value);

          if (discount > widget.amount) {
            showError('La réduction ne peut pas dépasser le montant brut');
            _discountController.text = '0';
            _netController.text = Convert.intToCurrency(widget.amount);
            return;
          }

          final net = widget.amount - discount;
          final formatted = Convert.intToCurrency(discount);

          if (_discountController.text != formatted) {
            _discountController.value = TextEditingValue(
              text: formatted,
              selection: TextSelection.collapsed(offset: formatted.length - 4),
            );
          }

          _netController.text = Convert.intToCurrency(net);
        } else {
          _netController.text = Convert.intToCurrency(widget.amount);
        }
      },
    );
  }

  Widget _buildNetField() {
    return TextFormField(
      controller: _netController,
      decoration: const InputDecoration(
        labelText: 'Montant net à rembourser',
        prefixIcon: Icon(FontAwesomeIcons.coins, size: 16),
        filled: true,
        fillColor: AppColors.bgElevated,
      ),
      readOnly: true,
      enabled: false,
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      decoration: const InputDecoration(
        labelText: 'Description',
        prefixIcon: Icon(FontAwesomeIcons.alignLeft, size: 16),
        hintText: 'Motif du remboursement',
        alignLabelWithHint: true,
      ),
      maxLines: 3,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return AppText.emptyField;
        }
        return null;
      },
    );
  }

  Widget _buildSubmitButton() {
    return BlocConsumer<SaleBloc, SaleState>(
      listener: (context, state) {
        if (state is SaleCompleted) {
          Navigator.pop(context);
          context.read<CartBloc>().add(const CartEmpty());
          context.read<SaleProductBloc>().add(const SaleProductInit());
          showSuccess('Remboursement enregistré avec succès');
        } else if (state is SaleError) {
          showError(state.message);
        }
      },
      builder: (context, state) {
        final isLoading = state is SaleProcessing;

        return SizedBox(
          width: double.infinity,
          child: ActionButton(
            label: isLoading ? 'Enregistrement...' : 'Enregistrer le remboursement',
            icon: FontAwesomeIcons.check,
            onPressed: () {
              if (isLoading) return;
              _submit();
            },
            variant: ActionButtonVariant.danger,
            isLoading: isLoading,
          ),
        );
      },
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final net = Convert.currencyToInt(_netController.text);
      final description = _descriptionController.text;

      context.read<SaleBloc>().add(SaleRefund(net: net, description: description));
    }
  }
}
