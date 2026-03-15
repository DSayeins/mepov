import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/hash.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_form_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/user/views/bloc/user_bloc.dart';

// ─────────────────────────────────────────────
//  USER CREATE FORM
// ─────────────────────────────────────────────

class UserCreateForm extends StatefulWidget {
  const UserCreateForm({super.key});

  @override
  State<UserCreateForm> createState() => _UserCreateFormState();
}

class _UserCreateFormState extends State<UserCreateForm> with NotificationMixin<UserCreateForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  UserRole _selectedRole = UserRole.caissier;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserSuccess) {
          context.read<UserBloc>().add(UserInit());
          Navigator.pop(context);
        } else if (state is UserFailure) {
          showError(state.message);
        }
      },
      child: BaseFormLayout(
        title: 'Nouvel utilisateur',
        subtitle: 'Créer un compte',
        icon: FontAwesomeIcons.userPlus,
        width: 480,
        actions: [_buildSubmitButton()],
        child: _buildForm(),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Nom ───────────────────────────────
          AppFormField(
            label: 'Nom complet',
            icon: FontAwesomeIcons.user,
            controller: _nameController,
            hint: 'Jean Dupont',
            validator: (v) => (v == null || v.isEmpty) ? AppTexts.emptyField : null,
          ),
          const SizedBox(height: AppSpacing.md),

          // ── Nom d'utilisateur ─────────────────
          AppFormField(
            label: "Nom d'utilisateur",
            icon: FontAwesomeIcons.at,
            controller: _usernameController,
            hint: 'jean.dupont',
            validator: (v) => (v == null || v.isEmpty) ? AppTexts.emptyField : null,
          ),
          const SizedBox(height: AppSpacing.md),

          // ── Mot de passe ──────────────────────
          AppFormField(
            label: 'Mot de passe',
            icon: FontAwesomeIcons.lock,
            controller: _passwordController,
            hint: 'Minimum 4 caractères',
            obscureText: _obscurePassword,
            suffix: IconButton(
              icon: Icon(
                _obscurePassword ? FontAwesomeIcons.eyeSlash : FontAwesomeIcons.eye,
                size: 14,
                color: AppColors.textMuted,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
            validator: (v) => (v == null || v.isEmpty) ? AppTexts.emptyField : null,
          ),
          const SizedBox(height: AppSpacing.md),

          // ── Rôle ──────────────────────────────
          AppDropdownField<UserRole>(
            label: 'Rôle',
            icon: FontAwesomeIcons.userShield,
            value: _selectedRole,
            onChanged: (v) => setState(() => _selectedRole = v ?? _selectedRole),
            items: UserRole.values.map((r) => DropdownMenuItem(value: r, child: Text(r.label))).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        final isLoading = state is UserProcess;
        return FormActionButton(
          label: isLoading ? AppTexts.process : AppTexts.save,
          icon: FontAwesomeIcons.floppyDisk,
          isLoading: isLoading,
          onPressed: _submit,
        );
      },
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    context.read<UserBloc>().add(
      UserStore({
        'name': _nameController.text.trim(),
        'username': _usernameController.text.trim(),
        'password': Hash.make(_passwordController.text),
        'role': _selectedRole.label,
        'state': true,
      }),
    );
  }
}
