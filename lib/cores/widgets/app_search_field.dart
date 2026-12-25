import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

/// Champ de recherche commun : écrans de liste, caisse et dialogues de choix.
///
/// Échap vide la recherche (sans effet sur un champ vide : Échap ferme alors le dialogue parent).
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    required this.onChanged,
    this.query = '',
    this.width = 260,
    this.hint = AppTexts.search,
    this.autofocus = false,
    this.onSubmitted,
    this.controller,
    this.focusNode,
  });

  /// Valeur initiale.
  final String query;
  final ValueChanged<String> onChanged;

  /// Largeur fixe ; `null` occupe toute la largeur disponible.
  final double? width;
  final String hint;
  final bool autofocus;

  /// Entrée (ou douchette : code puis Entrée) ; retourne vrai si la recherche doit être vidée. Le focus
  /// reste dans le champ pour enchaîner les codes.
  final bool Function(String)? onSubmitted;

  /// Pour lire ou vider la saisie depuis l'écran ; [query] est alors ignoré. Libéré par l'écran.
  final TextEditingController? controller;

  /// Pour remettre le focus dans le champ depuis l'écran, qui le libère.
  final FocusNode? focusNode;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late final TextEditingController _ctrl;
  late bool _hasText;

  @override
  void initState() {
    super.initState();
    _ctrl = widget.controller ?? TextEditingController(text: widget.query);
    _hasText = _ctrl.text.isNotEmpty;
    _ctrl.addListener(_onText);
  }

  void _onText() {
    if (_ctrl.text.isNotEmpty != _hasText) setState(() => _hasText = !_hasText);
  }

  @override
  void dispose() {
    _ctrl.removeListener(_onText);
    if (widget.controller == null) _ctrl.dispose();
    super.dispose();
  }

  void _clear() {
    _ctrl.clear();
    widget.onChanged('');
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent || event.logicalKey != LogicalKeyboardKey.escape || _ctrl.text.isEmpty) {
      return KeyEventResult.ignored;
    }
    _clear();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final onSubmitted = widget.onSubmitted;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: SizedBox(
        width: widget.width,
        height: 36,
        child: Semantics(
          // Champ vide : l'indication, identique, est déjà lue.
          label: _hasText ? widget.hint : null,
          child: TextField(
            controller: _ctrl,
            focusNode: widget.focusNode,
            autofocus: widget.autofocus,
            onChanged: widget.onChanged,
            onSubmitted: onSubmitted == null
                ? null
                : (q) {
                    if (onSubmitted(q)) _clear();
                  },
            // Garde le focus après Entrée : la douchette enchaîne les codes.
            onEditingComplete: onSubmitted == null ? null : () {},
            style: AppTextStyles.bodySm.copyWith(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: AppTextStyles.bodySm.copyWith(color: AppColors.textMuted),
              prefixIcon: const Icon(Icons.search_rounded, size: 16, color: AppColors.textMuted),
              // Bouton : atteignable au clavier (Tab, Entrée), avec son info-bulle.
              suffixIcon: _hasText
                  ? IconButton(
                      onPressed: _clear,
                      tooltip: AppTexts.searchClear,
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.close_rounded, size: 14, color: AppColors.textMuted),
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              border: OutlineInputBorder(
                borderRadius: AppRadius.small,
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.small,
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadius.small,
                borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
              ),
              filled: true,
              fillColor: AppColors.bgSurface,
            ),
          ),
        ),
      ),
    );
  }
}
