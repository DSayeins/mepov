import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

/// Puce de filtre sélectionnable, partagée par les écrans de liste.
/// Au clavier : Tab pour le focus, Entrée ou Espace pour activer, Suppr pour effacer.
class AppFilterChip extends StatefulWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
    this.color = AppColors.accent,
    this.bg = AppColors.accentSoft,
    this.icon,
    this.onClear,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  /// Couleur du texte et de la bordure quand la puce est active.
  final Color color;

  /// Fond quand la puce est active.
  final Color bg;

  final IconData? icon;

  /// Affiche une croix d'effacement quand renseigné.
  final VoidCallback? onClear;

  @override
  State<AppFilterChip> createState() => _AppFilterChipState();
}

class _AppFilterChipState extends State<AppFilterChip> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final fg = w.active ? w.color : AppColors.textMuted;
    final border = _focused
        ? AppColors.accent
        : w.active
        ? w.color.withValues(alpha: 0.4)
        : AppColors.border;

    return Semantics(
      // Lecteur d'écran : case cochée ou non (la couleur seule n'est pas lue).
      container: true,
      checked: w.active,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        shortcuts: {
          if (w.onClear != null) const SingleActivator(LogicalKeyboardKey.delete): const _ClearIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => w.onTap()),
          if (w.onClear != null) _ClearIntent: CallbackAction<_ClearIntent>(onInvoke: (_) => w.onClear!()),
        },
        child: GestureDetector(
          onTap: w.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
            decoration: BoxDecoration(
              color: w.active ? w.bg : AppColors.bgElevated,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (w.icon != null) ...[
                  Icon(w.icon, size: 14, color: fg),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Text(w.label, style: AppTextStyles.captionMedium.copyWith(fontWeight: FontWeight.w600, color: fg)),
                if (w.onClear != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Semantics(
                    container: true,
                    button: true,
                    label: AppTexts.dateRangeClear,
                    child: Tooltip(
                      message: AppTexts.dateRangeClear,
                      excludeFromSemantics: true,
                      child: GestureDetector(onTap: w.onClear, child: Icon(Icons.close_rounded, size: 14, color: fg)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ClearIntent extends Intent {
  const _ClearIntent();
}
