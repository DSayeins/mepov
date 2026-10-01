import 'package:flutter/material.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';

/// Puce de filtre sélectionnable, partagée par les écrans de liste.
class AppFilterChip extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final fg = active ? color : AppColors.textMuted;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: active ? bg : AppColors.bgElevated,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: active ? color.withValues(alpha: 0.4) : AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: fg),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg)),
              if (onClear != null) ...[
                const SizedBox(width: AppSpacing.xs),
                Tooltip(
                  message: AppTexts.dateRangeClear,
                  child: GestureDetector(onTap: onClear, child: Icon(Icons.close_rounded, size: 14, color: fg)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
