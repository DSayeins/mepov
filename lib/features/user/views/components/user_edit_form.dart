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
//  USER EDIT FORM
// ─────────────────────────────────────────────

class UserEditForm extends StatefulWidget {
  const UserEditForm({super.key, required this.user});

  final User user;

  @override
  State<UserEditForm> createState() => _UserEditFormState();
}

class _UserEditFormState extends State<UserEditForm> with NotificationMixin<UserEditForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  UserRole _selectedRole = UserRole.caissier;
  bool _obscurePassword = true;

  User get _user => widget.user;

  @override
  void initState() {
    super.initState();
    _nameController.text = _user.name;
    _usernameController.text = _user.username;
    _selectedRole = _user.role;
  }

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
        title: 'Modifier l\'utilisateur',
        subtitle: _user.name,
        icon: FontAwesomeIcons.userPen,
        width: 480,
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

          // ── Mot de passe (optionnel à l'édition) ──
          AppFormField(
            label: 'Nouveau mot de passe',
            icon: FontAwesomeIcons.lock,
            controller: _passwordController,
            hint: 'Laisser vide pour conserver l\'actuel',
            suffix: IconButton(
              icon: Icon(
                _obscurePassword ? FontAwesomeIcons.eyeSlash : FontAwesomeIcons.eye,
                size: 14,
                color: AppColors.textMuted,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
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

    final password = _passwordController.text;

    // Applique le nouveau hash uniquement si un mot de passe est saisi
    final updated = _user.copyWith(
      name: _nameController.text.trim(),
      username: _usernameController.text.trim(),
      role: _selectedRole,
      password: password.isNotEmpty ? Hash.make(password) : null,
    );

    context.read<UserBloc>().add(UserUpdate(updated));
  }
}
