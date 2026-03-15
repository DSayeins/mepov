import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/models/supplier.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_form_layout.dart';
import 'package:mepov/features/supplier/view/bloc/supplier_bloc.dart';

class SupplierCreateForm extends StatefulWidget {
  const SupplierCreateForm({super.key});

  @override
  State<SupplierCreateForm> createState() => _SupplierCreateFormState();
}

class _SupplierCreateFormState extends BaseFormState<SupplierCreateForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();
  final _nameFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKeyPress);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyPress);
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  bool _handleKeyPress(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.escape) {
        Navigator.pop(context);
        return true;
      }
      if (event.logicalKey == LogicalKeyboardKey.enter && HardwareKeyboard.instance.isControlPressed) {
        _submit();
        return true;
      }
    }
    return false;
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<SupplierBloc>().add(
        SupplierCreate(
          Supplier(
            id: 0,
            name: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
            email: _emailController.text.trim(),
            address: _addressController.text.trim(),
            notes: _notesController.text.trim(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SupplierBloc, SupplierState>(
      listener: (context, state) {
        if (state is SupplierCreated) {
          showSuccess('Fournisseur ajouté');
          Navigator.pop(context);
        } else if (state is SupplierError) {
          showError(state.message);
        }
      },
      builder: (context, state) {
        final isLoading = state is SupplierProcessing;
        return BaseFormLayout(
          title: 'Nouveau fournisseur',
          icon: FontAwesomeIcons.truck,
          gradientColors: const [Color(0xFF059669), Color(0xFF065F46)],
          actions: [
            FormActionButton(
              label: isLoading ? 'Enregistrement...' : 'Ajouter le fournisseur',
              icon: FontAwesomeIcons.floppyDisk,
              isLoading: isLoading,
              onPressed: _submit,
            ),
          ],
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                AppFormField(
                  label: 'Nom',
                  hint: 'Nom du fournisseur',
                  icon: FontAwesomeIcons.building,
                  controller: _nameController,
                  focusNode: _nameFocus,
                  autoFocus: true,
                  validator: (v) => (v == null || v.isEmpty) ? 'Champ requis' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: AppFormField(
                        label: 'Téléphone',
                        hint: 'Ex: +226 XX XX XX XX',
                        icon: FontAwesomeIcons.phone,
                        controller: _phoneController,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppFormField(
                        label: 'Email',
                        hint: 'contact@fournisseur.com',
                        icon: FontAwesomeIcons.envelope,
                        controller: _emailController,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: 'Adresse',
                  hint: 'Adresse physique',
                  icon: FontAwesomeIcons.locationDot,
                  controller: _addressController,
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: 'Notes',
                  hint: 'Informations complémentaires...',
                  icon: FontAwesomeIcons.noteSticky,
                  controller: _notesController,
                  maxLines: 3,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
