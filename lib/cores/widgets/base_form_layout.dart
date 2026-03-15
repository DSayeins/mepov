import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';

// ─────────────────────────────────────────────
//  BASE FORM DIALOG
// ─────────────────────────────────────────────

class BaseFormLayout extends StatelessWidget {
  const BaseFormLayout({
    super.key,
    required this.title,
    required this.icon,
    this.subtitle,
    this.child,
    this.actions,
    this.width = 500,
    this.gradientColors = const [AppColors.accent, AppColors.gradientSecondary],
  });

  final String title;
  final IconData icon;
  final String? subtitle;
  final Widget? child;
  final List<Widget>? actions;
  final double width;
  final List<Color> gradientColors;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.xxl),
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: 300, maxWidth: width),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BaseFormHeader(title: title, subtitle: subtitle, icon: icon, gradientColors: gradientColors),
              const Divider(height: 1, color: AppColors.border),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ?child,
                      if (actions != null && actions!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.lg),
                        ...actions!,
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  BASE FORM HEADER
// ─────────────────────────────────────────────

class BaseFormHeader extends StatelessWidget {
  const BaseFormHeader({
    super.key,
    required this.title,
    required this.icon,
    this.subtitle,
    this.gradientColors = const [AppColors.accent, AppColors.gradientSecondary],
  });

  final String title;
  final IconData icon;
  final String? subtitle;
  final List<Color> gradientColors;

  // Couleur semi-transparente blanche réutilisée deux fois
  static const Color _overlayWhite = Color(0x33FFFFFF);

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: gradientColors, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Row(
          children: [
            // ── Icône ─────────────────────────
            DecoratedBox(
              decoration: BoxDecoration(color: _overlayWhite, borderRadius: BorderRadius.circular(AppRadius.md)),
              child: SizedBox(width: 48, height: 48, child: Icon(icon, color: Colors.white, size: 22)),
            ),
            const SizedBox(width: AppSpacing.lg),

            // ── Titre + sous-titre ─────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.h3.copyWith(color: Colors.white, fontSize: 18)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withValues(alpha: 0.80)),
                    ),
                  ],
                ],
              ),
            ),

            // ── Bouton fermer ─────────────────
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(FontAwesomeIcons.xmark, color: Colors.white, size: 18),
              style: IconButton.styleFrom(
                backgroundColor: _overlayWhite,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  FORM ACTION BUTTON
//  Délègue à ActionButton.
//  `variant` est prioritaire sur `isDestructive`.
// ─────────────────────────────────────────────

class FormActionButton extends StatelessWidget {
  const FormActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.variant,
    this.isLoading = false,
    this.isDestructive = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final ActionButtonVariant? variant;
  final bool isLoading;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    return ActionButton(
      label: label,
      icon: icon,
      onPressed: onPressed,
      isLoading: isLoading,
      size: ActionButtonSize.large,
      variant: variant ?? (isDestructive ? ActionButtonVariant.danger : ActionButtonVariant.primary),
    );
  }
}

// ─────────────────────────────────────────────
//  APP FORM FIELD
// ─────────────────────────────────────────────

class AppFormField extends StatefulWidget {
  const AppFormField({
    super.key,
    required this.label,
    required this.icon,
    this.controller,
    this.validator,
    this.onChanged,
    this.readOnly = false,
    this.enabled = true,
    this.inputFormatters,
    this.hint,
    this.prefix,
    this.suffix,
    this.autoFocus = false,
    this.maxLines = 1,
    this.focusNode,
    this.keyboardType,
    this.obscureText = false,
  });

  final String label;
  final IconData icon;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final bool readOnly;
  final bool enabled;
  final List<TextInputFormatter>? inputFormatters;
  final String? hint;
  final Widget? prefix;
  final Widget? suffix;
  final bool autoFocus;
  final int maxLines;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final bool obscureText;

  @override
  State<AppFormField> createState() => _AppFormFieldState();
}

class _AppFormFieldState extends State<AppFormField> {
  bool _isFocused = false;
  bool _hasError = false;
  String? _errorText;

  // ── Règles visuelles d'état ──────────────────
  //  priorité : disabled > readOnly > error > focused > idle

  Color get _borderColor {
    if (!widget.enabled) return AppColors.border;
    if (widget.readOnly) return AppColors.borderStrong;
    if (_hasError) return AppColors.danger;
    if (_isFocused) return AppColors.accent;
    return AppColors.border;
  }

  Color get _bgColor {
    if (!widget.enabled) return AppColors.bgBase;
    if (widget.readOnly) return AppColors.bgSurface;
    if (_hasError) return AppColors.dangerSoft;
    return AppColors.bgElevated;
  }

  Color get _iconColor {
    if (!widget.enabled || widget.readOnly) return AppColors.textMuted;
    if (_hasError) return AppColors.danger;
    if (_isFocused) return AppColors.accent;
    return AppColors.textMuted;
  }

  // Label coloré selon l'état
  Color get _labelColor {
    if (!widget.enabled || widget.readOnly) return AppColors.textMuted;
    if (_hasError) return AppColors.danger;
    if (_isFocused) return AppColors.accent;
    return AppColors.textSecondary;
  }

  double get _borderWidth => _isFocused && widget.enabled && !widget.readOnly ? 2 : 1;

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (hasFocus) => setState(() => _isFocused = hasFocus),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: _bgColor,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: _borderColor, width: _borderWidth),
              // Glow subtil au focus
              boxShadow: _isFocused && widget.enabled && !widget.readOnly
                  ? [BoxShadow(color: AppColors.accentGlow, blurRadius: 6, spreadRadius: 0)]
                  : null,
            ),
            child: Row(
              children: [
                // ── Icône animée ─────────────────
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    // Icône verrou si readOnly
                    widget.readOnly ? FontAwesomeIcons.lock : widget.icon,
                    key: ValueKey(widget.readOnly),
                    size: 14,
                    color: _iconColor,
                  ),
                ),
                if (widget.prefix != null) ...[const SizedBox(width: AppSpacing.sm), widget.prefix!],
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Label animé ──────────────
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: AppTextStyles.label.copyWith(color: _labelColor),
                        child: Text(widget.label),
                      ),
                      const SizedBox(height: 2),
                      TextFormField(
                        controller: widget.controller,
                        readOnly: widget.readOnly,
                        enabled: widget.enabled,
                        autofocus: widget.autoFocus,
                        inputFormatters: widget.inputFormatters,
                        maxLines: widget.obscureText ? 1 : widget.maxLines,
                        obscureText: widget.obscureText,
                        focusNode: widget.focusNode,
                        keyboardType: widget.keyboardType,
                        cursorColor: AppColors.accent,
                        cursorHeight: 16,
                        cursorWidth: 2,
                        style: AppTextStyles.bodyStrong.copyWith(
                          color: widget.enabled ? AppColors.textPrimary : AppColors.textMuted,
                        ),
                        decoration: InputDecoration(
                          hintText: widget.hint,
                          hintStyle: AppTextStyles.placeholder,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          isCollapsed: true,
                          suffixIcon: widget.suffix,
                          errorStyle: const TextStyle(height: 0, fontSize: 0),
                        ),
                        validator: (value) {
                          if (widget.validator == null) return null;
                          final error = widget.validator!(value);
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) {
                              setState(() {
                                _hasError = error != null;
                                _errorText = error;
                              });
                            }
                          });
                          return error;
                        },
                        onChanged: widget.onChanged,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Message d'erreur animé ────────────
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: _errorText != null
                ? Padding(
                    padding: const EdgeInsets.only(left: AppSpacing.md, top: AppSpacing.xs),
                    child: Row(
                      children: [
                        const Icon(FontAwesomeIcons.circleExclamation, size: 10, color: AppColors.danger),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(child: Text(_errorText!, style: AppTextStyles.error)),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  APP DROPDOWN FIELD
// ─────────────────────────────────────────────

class AppDropdownField<T> extends StatefulWidget {
  const AppDropdownField({
    super.key,
    required this.label,
    required this.icon,
    required this.value,
    required this.items,
    required this.onChanged,
    this.enabled = true,
    this.hint,
  });

  final String label;
  final IconData icon;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final bool enabled;
  final String? hint;

  @override
  State<AppDropdownField<T>> createState() => _AppDropdownFieldState<T>();
}

class _AppDropdownFieldState<T> extends State<AppDropdownField<T>> {
  bool _isOpen = false;

  Color get _borderColor => _isOpen ? AppColors.accent : AppColors.border;
  Color get _bgColor => widget.enabled ? AppColors.bgElevated : AppColors.bgBase;
  Color get _iconColor => _isOpen ? AppColors.accent : AppColors.textMuted;
  Color get _labelColor => _isOpen ? AppColors.accent : AppColors.textSecondary;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: _borderColor, width: _isOpen ? 2 : 1),
        boxShadow: _isOpen ? [BoxShadow(color: AppColors.accentGlow, blurRadius: 6, spreadRadius: 0)] : null,
      ),
      child: Row(
        children: [
          // ── Icône animée ─────────────────────
          Icon(widget.icon, size: 14, color: _iconColor),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Label animé ──────────────────
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: AppTextStyles.label.copyWith(color: _labelColor),
                  child: Text(widget.label),
                ),
                const SizedBox(height: 2),
                DropdownButtonHideUnderline(
                  child: DropdownButton<T>(
                    value: widget.value,
                    isExpanded: true,
                    dropdownColor: AppColors.bgSurface,
                    style: AppTextStyles.bodyStrong,
                    // Icône chevron animée (rotation à l'ouverture)
                    icon: AnimatedRotation(
                      turns: _isOpen ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(FontAwesomeIcons.chevronDown, size: 11, color: AppColors.textMuted),
                    ),
                    hint: widget.hint != null ? Text(widget.hint!, style: AppTextStyles.placeholder) : null,
                    items: widget.items,
                    onChanged: widget.enabled ? widget.onChanged : null,
                    onTap: () => setState(() => _isOpen = !_isOpen),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  BASE FORM STATE
//  Classe de base pour tous les State de formulaires.
//  Inclut NotificationMixin automatiquement.
//
//  Usage :
//    class _MyFormState extends BaseFormState<MyForm> {
//      @override
//      Widget build(BuildContext context) { ... }
//    }
//
//  Disponible sans import supplémentaire :
//    showSuccess('Enregistré');
//    showError('Erreur');
//    showWarning('Attention');
//    showInfo('Info');
// ─────────────────────────────────────────────

abstract class BaseFormState<T extends StatefulWidget> extends State<T> with NotificationMixin<T> {}

// ─────────────────────────────────────────────
//  DÉPRÉCIÉS — conservés pour compatibilité
// ─────────────────────────────────────────────

@Deprecated('Passer actions: [...] directement à BaseFormDialog')
class BaseFormActions extends StatelessWidget {
  const BaseFormActions({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
}

@Deprecated('Utiliser NotificationMixin + Navigator.pop(context) directement')
class FormHelpers {
  FormHelpers._();
  static void close(BuildContext context) => Navigator.pop(context);
  static void closeWithResult<T>(BuildContext context, T result) => Navigator.pop(context, result);
}
