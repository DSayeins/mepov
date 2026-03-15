import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_form_layout.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/models/customer.dart';
import 'package:mepov/features/customer/view/bloc/customer_bloc.dart';

// ─────────────────────────────────────────────
//  CUSTOMER CREATE FORM
//  Formulaire de création de client
// ─────────────────────────────────────────────

class CustomerCreateForm extends StatefulWidget {
  const CustomerCreateForm({super.key});

  @override
  State<CustomerCreateForm> createState() => _CustomerCreateFormState();
}

class _CustomerCreateFormState extends BaseFormState<CustomerCreateForm> {
  final _formKey = GlobalKey<FormState>();
  final _firstnameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _cityController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _firstnameController.dispose();
    _lastnameController.dispose();
    _cityController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseFormLayout(
      title: 'Nouveau client',
      subtitle: 'Ajouter une fiche client',
      icon: FontAwesomeIcons.userPlus,
      width: 500,
      actions: [_buildSubmitButton()],
      child: _buildForm(),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: AppFormField(
                  label: 'Nom',
                  icon: FontAwesomeIcons.signature,
                  controller: _lastnameController,
                  hint: 'Ex: Dupont',
                  validator: (value) {
                    if (value == null || value.isEmpty) return AppTexts.emptyField;
                    if (value.length < 2) return AppTexts.toShort;
                    return null;
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppFormField(
                  label: 'Prénom',
                  icon: FontAwesomeIcons.user,
                  controller: _firstnameController,
                  hint: 'Ex: Jean',
                  validator: (value) {
                    if (value == null || value.isEmpty) return AppTexts.emptyField;
                    if (value.length < 2) return AppTexts.toShort;
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppFormField(
            label: 'Quartier',
            icon: FontAwesomeIcons.locationDot,
            controller: _cityController,
            hint: 'Ex: Cocody',
            validator: (value) {
              if (value == null || value.isEmpty) return AppTexts.emptyField;
              if (value.length < 2) return AppTexts.toShort;
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AppFormField(
            label: 'Téléphone',
            icon: FontAwesomeIcons.phone,
            controller: _phoneController,
            hint: 'Ex: 0102030405',
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
              LengthLimitingTextInputFormatter(10),
            ],
            validator: (value) {
              if (value == null || value.isEmpty) return AppTexts.emptyField;
              if (value.length < 8) return AppTexts.invalidPhone;
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return BlocConsumer<CustomerBloc, CustomerState>(
      listener: (context, state) {
        if (state is CustomerCreated) {
          Navigator.pop(context);
          showSuccess(AppTexts.customerRegistered);
        } else if (state is CustomerError) {
          showError(state.message);
        }
      },
      builder: (context, state) {
        _isLoading = state is CustomerProcessing;

        return FormActionButton(
          label: _isLoading ? 'Création...' : 'Créer le client',
          icon: FontAwesomeIcons.check,
          // ✅ Correction : backgroundColor au lieu de variant
          variant: ActionButtonVariant.primary,
          isLoading: _isLoading,
          onPressed: _submit,
        );
      },
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final customer = Customer(
        id: 0,
        firstname: _firstnameController.text.trim(),
        lastname: _lastnameController.text.trim(),
        city: _cityController.text.trim(),
        phone: _phoneController.text.trim(),
      );

      context.read<CustomerBloc>().add(CustomerCreate(customer));
    }
  }
}
