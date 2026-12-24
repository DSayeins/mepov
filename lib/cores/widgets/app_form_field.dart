import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

/// Champ de formulaire du design system. Avec [obscureText] (mot de passe), un bouton permet
/// d'afficher ou de masquer la saisie.
class AppFormField extends StatefulWidget {
  const AppFormField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.enabled = true,
    this.autofocus = false,
    this.maxLines = 1,
    this.obscureText = false,
    this.onSubmitted,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final bool enabled;
  final bool autofocus;
  final int maxLines;
  final bool obscureText;
  final ValueChanged<String>? onSubmitted;

  /// Action d'Entrée ; `TextInputAction.next` passe au champ suivant (Flutter déplace le focus).
  final TextInputAction? textInputAction;

  @override
  State<AppFormField> createState() => _AppFormFieldState();
}

class _AppFormFieldState extends State<AppFormField> {
  late bool _obscured = widget.obscureText;

  @override
  Widget build(BuildContext context) {
    final w = widget;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(w.label, style: AppTextStyles.inputLabel),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          label: w.label,
          child: TextFormField(
            controller: w.controller,
            keyboardType: w.keyboardType,
            inputFormatters: w.inputFormatters,
            validator: w.validator,
            enabled: w.enabled,
            autofocus: w.autofocus,
            maxLines: w.maxLines,
            obscureText: _obscured,
            onFieldSubmitted: w.onSubmitted,
            textInputAction: w.textInputAction,
            textAlignVertical: w.maxLines > 1 ? TextAlignVertical.top : TextAlignVertical.center,
            style: AppTextStyles.input.copyWith(
              color: w.enabled ? AppColors.textPrimary : AppColors.textMuted,
            ),
            decoration: InputDecoration(
              hintText: w.hint,
              hintStyle: AppTextStyles.inputHint,
              suffixIcon: w.obscureText
                  ? IconButton(
                      onPressed: () => setState(() => _obscured = !_obscured),
                      tooltip: _obscured ? AppTexts.passwordShow : AppTexts.passwordHide,
                      icon: Icon(
                        _obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              border: OutlineInputBorder(
                borderRadius: AppRadius.small,
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.small,
                borderSide: const BorderSide(color: AppColors.border),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.small,
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadius.small,
                borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: AppRadius.small,
                borderSide: const BorderSide(color: AppColors.danger),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: AppRadius.small,
                borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
              ),
              filled: true,
              fillColor: w.enabled ? AppColors.bgSurface : AppColors.bgElevated,
            ),
          ),
        ),
      ],
    );
  }
}
