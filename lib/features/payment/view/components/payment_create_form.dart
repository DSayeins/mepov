import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_form_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/features/payment/view/bloc/payment_bloc.dart';

// ─────────────────────────────────────────────
//  PAYMENT CREATE FORM
//  Formulaire d'ajout de paiement
// ─────────────────────────────────────────────

class PaymentCreateForm extends StatefulWidget {
  const PaymentCreateForm({super.key, required this.transactionId, required this.remain});

  final int transactionId;
  final int remain;

  @override
  State<PaymentCreateForm> createState() => _PaymentCreateFormState();
}

class _PaymentCreateFormState extends State<PaymentCreateForm> with NotificationMixin<PaymentCreateForm> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _remainingController = TextEditingController();
  final _methodController = TextEditingController(text: 'espèce');
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _amountController.text = '';
    _remainingController.text = Convert.intToCurrency(widget.remain);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _remainingController.dispose();
    _methodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseFormLayout(
      title: 'Nouveau paiement',
      subtitle: 'Ajouter un paiement pour cette transaction',
      icon: FontAwesomeIcons.moneyBillTransfer,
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
          _buildAmountField(),
          const SizedBox(height: AppSpacing.md),
          _buildMethodField(),
          const SizedBox(height: AppSpacing.md),
          _buildRemainingField(),
        ],
      ),
    );
  }

  Widget _buildAmountField() {
    return TextFormField(
      controller: _amountController,
      decoration: InputDecoration(
        labelText: 'Montant',
        prefixIcon: const Icon(FontAwesomeIcons.sackDollar, size: 16),
        hintText: '0 CFA',
      ),
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      keyboardType: const TextInputType.numberWithOptions(decimal: false),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return AppText.emptyField;
        }
        final amount = Convert.currencyToInt(value);
        if (amount <= 0) {
          return AppText.equalToZero;
        }
        if (amount > widget.remain) {
          return 'Le montant ne peut pas dépasser le reste à payer';
        }
        return null;
      },
      onChanged: (value) {
        if (value.isNotEmpty) {
          final amount = Convert.currencyToInt(value);
          final formatted = Convert.intToCurrency(amount);

          // Only update if different to avoid cursor jumps
          if (_amountController.text != formatted) {
            _amountController.value = TextEditingValue(
              text: formatted,
              selection: TextSelection.collapsed(offset: formatted.length - 4),
            );
          }

          // Update remaining amount
          final remaining = widget.remain - amount;
          _remainingController.text = Convert.intToCurrency(remaining);
        } else {
          _remainingController.text = Convert.intToCurrency(widget.remain);
        }
      },
    );
  }

  Widget _buildMethodField() {
    return DropdownButtonFormField<String>(
      initialValue: 'espèce',
      decoration: const InputDecoration(
        labelText: 'Méthode de paiement',
        prefixIcon: Icon(FontAwesomeIcons.creditCard, size: 16),
      ),
      items: const [
        DropdownMenuItem(value: 'espèce', child: Text('Espèce')),
        DropdownMenuItem(value: 'mobile', child: Text('Mobile Money')),
        DropdownMenuItem(value: 'cheque', child: Text('Chèque')),
        DropdownMenuItem(value: 'virement', child: Text('Virement')),
      ],
      onChanged: (value) {
        if (value != null) {
          _methodController.text = value;
        }
      },
    );
  }

  Widget _buildRemainingField() {
    return TextFormField(
      controller: _remainingController,
      decoration: const InputDecoration(
        labelText: 'Restant après paiement',
        prefixIcon: Icon(FontAwesomeIcons.coins, size: 16),
      ),
      readOnly: true,
      enabled: false,
    );
  }

  Widget _buildSubmitButton() {
    return BlocConsumer<PaymentBloc, PaymentState>(
      listener: (context, state) {
        if (state is PaymentAdded) {
          Navigator.pop(context);
          showSuccess('Paiement ajouté avec succès');
        } else if (state is PaymentError) {
          showError(state.message);
        }
      },
      builder: (context, state) {
        _isLoading = state is PaymentProcessing;

        return SizedBox(
          width: double.infinity,
          child: ActionButton(
            label: _isLoading ? 'Ajout...' : 'Ajouter le paiement',
            icon: FontAwesomeIcons.check,
            onPressed: () {
              if (!_isLoading) _submit();
            },
            variant: ActionButtonVariant.success,
            isLoading: _isLoading,
          ),
        );
      },
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final payment = Payment(
        id: 0,
        saleId: widget.transactionId,
        cashierId: 0, // Will be set by controller
        method: _methodController.text,
        amount: Convert.currencyToInt(_amountController.text),
        date: DateTime.now(),
        discount: 0,
      );

      context.read<PaymentBloc>().add(PaymentAdd(payment));
    }
  }
}
