import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_form_field.dart';
import 'package:mepov/cores/widgets/app_form_dialog.dart';
import 'package:mepov/features/user/presentation/bloc/user_bloc.dart';

// ─────────────────────────────────────────────
//  FORM DIALOG
// ─────────────────────────────────────────────

class UserFormDialog extends StatefulWidget {
  const UserFormDialog._({this.user});

  final User? user;

  static void show(BuildContext context, {User? user}) {
    showFormDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<UserBloc>(),
        child: UserFormDialog._(user: user),
      ),
    );
  }

  @override
  State<UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtr = TextEditingController(text: widget.user?.name ?? '');
  late final _usernameCtr = TextEditingController(text: widget.user?.username ?? '');
  final _passwordCtr = TextEditingController();
  late UserRole _role = widget.user?.role ?? UserRole.cashier;

  bool get _isEdit => widget.user != null;

  @override
  void dispose() {
    _nameCtr.dispose();
    _usernameCtr.dispose();
    _passwordCtr.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_isEdit) {
      context.read<UserBloc>().add(UpdateUserRequested(
        id: widget.user!.id,
        name: _nameCtr.text.trim(),
        username: _usernameCtr.text.trim(),
        role: _role,
        password: _passwordCtr.text.isEmpty ? null : _passwordCtr.text,
      ));
    } else {
      context.read<UserBloc>().add(CreateUserRequested(
        name: _nameCtr.text.trim(),
        username: _usernameCtr.text.trim(),
        password: _passwordCtr.text,
        role: _role,
      ));
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEdit ? AppTexts.userEdit : AppTexts.userAdd, style: AppTextStyles.h3),
      content: SizedBox(
        width: 360,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppFormField(
                label: AppTexts.userNameLabel,
                hint: AppTexts.userNameHint,
                controller: _nameCtr,
                validator: (v) => (v == null || v.trim().isEmpty) ? AppTexts.emptyField : null,
              ),
              const SizedBox(height: AppSpacing.md),
              AppFormField(
                label: AppTexts.usernameLabel,
                hint: AppTexts.usernameHint,
                controller: _usernameCtr,
                validator: (v) => (v == null || v.trim().isEmpty) ? AppTexts.usernameError : null,
              ),
              const SizedBox(height: AppSpacing.md),
              AppFormField(
                label: _isEdit ? AppTexts.userPasswordChangeLabel : AppTexts.passwordLabel,
                hint: _isEdit ? AppTexts.userPasswordChangeHint : AppTexts.passwordHint,
                controller: _passwordCtr,
                obscureText: true,
                validator: _isEdit
                    ? (v) {
                        if (v != null && v.isNotEmpty && v.length < 6) return AppTexts.passwordMinLength;
                        return null;
                      }
                    : (v) {
                        if (v == null || v.isEmpty) return AppTexts.passwordError;
                        if (v.length < 6) return AppTexts.passwordMinLength;
                        return null;
                      },
              ),
              const SizedBox(height: AppSpacing.md),
              _RolePicker(value: _role, onChanged: (r) => setState(() => _role = r)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text(AppTexts.cancel)),
        FilledButton(onPressed: _submit, child: Text(_isEdit ? AppTexts.save : AppTexts.add)),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  ROLE PICKER
// ─────────────────────────────────────────────

class _RolePicker extends StatelessWidget {
  const _RolePicker({required this.value, required this.onChanged});

  final UserRole value;
  final ValueChanged<UserRole> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppTexts.userRoleLabel, style: AppTextStyles.inputLabel),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: UserRole.values.map((role) {
            final label = switch (role) {
              UserRole.admin   => AppTexts.userRoleAdmin,
              UserRole.manager => AppTexts.userRoleManager,
              UserRole.cashier => AppTexts.userRoleCashier,
            };
            final active = value == role;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xs),
                child: _RoleChip(label: label, active: active, onTap: () => onChanged(role)),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      // Lecteur d'écran : choix exclusif, annoncé comme bouton radio.
      container: true,
      inMutuallyExclusiveGroup: true,
      checked: active,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: active ? AppColors.accentSoft : AppColors.bgElevated,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: active ? AppColors.accent.withValues(alpha: 0.4) : AppColors.border),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.captionMedium.copyWith(fontWeight: FontWeight.w600, color: active ? AppColors.accent : AppColors.textMuted),
            ),
          ),
        ),
      ),
    );
  }
}
