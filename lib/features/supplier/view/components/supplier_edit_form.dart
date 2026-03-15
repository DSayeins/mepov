import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/models/supplier.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_form_layout.dart';
import 'package:mepov/features/supplier/view/bloc/supplier_bloc.dart';

class SupplierEditForm extends StatefulWidget {
  const SupplierEditForm({super.key, required this.supplier});
  final Supplier supplier;

  @override
  State<SupplierEditForm> createState() => _SupplierEditFormState();
}

class _SupplierEditFormState extends BaseFormState<SupplierEditForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    final s = widget.supplier;
    _nameController = TextEditingController(text: s.name);
    _phoneController = TextEditingController(text: s.phone);
    _emailController = TextEditingController(text: s.email);
    _addressController = TextEditingController(text: s.address);
    _notesController = TextEditingController(text: s.notes);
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
        SupplierUpdate(
          widget.supplier.copyWith(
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
        if (state is SupplierUpdated) {
          showSuccess('Fournisseur modifié');
          Navigator.pop(context);
        } else if (state is SupplierError) {
          showError(state.message);
        }
      },
      builder: (context, state) {
        final isLoading = state is SupplierProcessing;
        return BaseFormLayout(
          title: 'Modifier le fournisseur',
          subtitle: widget.supplier.name,
          icon: FontAwesomeIcons.penToSquare,
          gradientColors: const [Color(0xFFF59E0B), Color(0xFFD97706)],
          actions: [
            FormActionButton(
              label: isLoading ? 'Mise à jour...' : 'Mettre à jour',
              icon: FontAwesomeIcons.rotate,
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
