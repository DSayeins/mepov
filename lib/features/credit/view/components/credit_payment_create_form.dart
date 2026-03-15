import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/credit_data.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_form_layout.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/features/credit/view/bloc/credit_bloc.dart';

// ─────────────────────────────────────────────
//  CREDIT PAYMENT CREATE FORM
// ─────────────────────────────────────────────

class CreditPaymentCreateForm extends StatefulWidget {
  const CreditPaymentCreateForm({super.key, required this.credit});

  final CreditData credit;

  @override
  State<CreditPaymentCreateForm> createState() => _CreditPaymentCreateFormState();
}

class _CreditPaymentCreateFormState extends BaseFormState<CreditPaymentCreateForm> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  String _selectedMethod = _paymentMethods.first;
  int _enteredAmount = 0;

  static const _paymentMethods = ['Espèces', 'Nita', 'Amanata', 'Virement', 'Chèque'];

  // Calculé — pas stocké en state
  int get _remainingAmount => widget.credit.remain - _enteredAmount;

  CreditData get _credit => widget.credit;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CreditBloc, CreditState>(
      listener: (context, state) {
        if (state is CreditPaymentAdded) {
          Navigator.pop(context);
          showSuccess('Paiement enregistré avec succès');
        } else if (state is CreditError) {
          showError(state.message);
        }
      },
      child: BaseFormLayout(
        title: 'Nouveau paiement',
        subtitle: _credit.fullname,
        icon: FontAwesomeIcons.handHoldingDollar,
        width: 500,
        child: _buildForm(),
        actions: [_buildSubmitButton()],
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Résumé du solde restant ───────────
          _RemainCard(amount: _credit.remain),
          const SizedBox(height: AppSpacing.xl),

          // ── Méthode de paiement ───────────────
          AppDropdownField<String>(
            label: 'Méthode de paiement',
            icon: FontAwesomeIcons.creditCard,
            value: _selectedMethod,
            items: _paymentMethods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
            onChanged: (v) => setState(() => _selectedMethod = v ?? _selectedMethod),
          ),
          const SizedBox(height: AppSpacing.md),

          // ── Montant saisi ─────────────────────
          AppFormField(
            label: 'Montant du paiement',
            icon: FontAwesomeIcons.sackDollar,
            controller: _amountController,
            hint: '0 FCFA',
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (value) {
              if (value == null || value.isEmpty) return AppTexts.emptyField;
              if (_enteredAmount <= 0) return AppTexts.equalToZero;
              if (_enteredAmount > _credit.remain) {
                return 'Le montant ne peut pas dépasser le reste dû';
              }
              return null;
            },
            onChanged: (value) => setState(() {
              _enteredAmount = value.isNotEmpty ? Convert.currencyToInt(value) : 0;
            }),
          ),
          const SizedBox(height: AppSpacing.md),

          // ── Solde restant (calculé, lecture seule) ──
          _RemainingField(amount: _remainingAmount),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return BlocBuilder<CreditBloc, CreditState>(
      builder: (context, state) {
        final isLoading = state is CreditProcessing;
        return FormActionButton(
          label: isLoading ? 'Traitement...' : 'Enregistrer le paiement',
          icon: FontAwesomeIcons.check,
          // ✅ Correction : backgroundColor au lieu de variant
          variant: ActionButtonVariant.primary,
          isLoading: isLoading,
          onPressed: _submit,
        );
      },
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    context.read<CreditBloc>().add(
      CreditAddPayment(
        Payment(
          id: 0,
          saleId: _credit.id,
          cashierId: 0,
          method: _selectedMethod,
          amount: _enteredAmount,
          date: DateTime.now(),
          discount: 0,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  REMAIN CARD
//  Affiche le montant total restant à payer.
// ─────────────────────────────────────────────

class _RemainCard extends StatelessWidget {
  const _RemainCard({required this.amount});
  final int amount;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        // ✅ SDK ≥ 3.10 : withValues conservé
        color: AppColors.danger.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.30)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.20),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: const SizedBox(
                width: 40,
                height: 40,
                child: Icon(FontAwesomeIcons.triangleExclamation, size: 16, color: AppColors.danger),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Montant restant dû', style: AppTextStyles.label),
                  const SizedBox(height: 2),
                  Text(
                    Convert.intToCurrency(amount),
                    style: AppTextStyles.amountLarge.copyWith(color: AppColors.danger),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  REMAINING FIELD
//  Affiche le solde restant après saisie.
//  Se colore en vert quand il atteint 0.
// ─────────────────────────────────────────────

class _RemainingField extends StatelessWidget {
  const _RemainingField({required this.amount});
  final int amount;

  @override
  Widget build(BuildContext context) {
    final isPaid = amount <= 0;

    return AppFormField(
      label: 'Solde après paiement',
      icon: FontAwesomeIcons.wallet,
      controller: TextEditingController(text: Convert.intToCurrency(amount.clamp(0, double.maxFinite.toInt()))),
      readOnly: true,
      enabled: false,
      suffix: isPaid
          ? const Padding(
              padding: EdgeInsets.only(right: AppSpacing.sm),
              child: Icon(FontAwesomeIcons.circleCheck, size: 14, color: AppColors.success),
            )
          : null,
    );
  }
}
