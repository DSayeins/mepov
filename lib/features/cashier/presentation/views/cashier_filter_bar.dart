import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/enums/date_preset.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';

final _dayFmt = DateFormat('dd/MM/yyyy', 'fr_FR');

/// Filtres de période : préréglages (un nouveau clic désactive le filtre actif)
/// et plage personnalisée [customRange], jours de début et de fin inclus.
class CashierFilterBar extends StatelessWidget {
  const CashierFilterBar({
    super.key,
    required this.selected,
    required this.customRange,
    required this.onSelected,
    required this.onCustomPressed,
    required this.onCustomCleared,
  });

  final DatePreset? selected;
  final DateTimeRange? customRange;
  final ValueChanged<DatePreset> onSelected;
  final VoidCallback onCustomPressed;
  final VoidCallback onCustomCleared;

  @override
  Widget build(BuildContext context) {
    final range = customRange;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        for (final preset in DatePreset.values)
          _FilterChip(label: preset.label, active: selected == preset, onTap: () => onSelected(preset)),
        _FilterChip(
          label: range == null ? AppTexts.dateCustom : '${_dayFmt.format(range.start)} – ${_dayFmt.format(range.end)}',
          active: range != null,
          icon: Icons.date_range_rounded,
          onTap: onCustomPressed,
          onClear: range == null ? null : onCustomCleared,
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.active, required this.onTap, this.icon, this.onClear});

  final String label;
  final bool active;
  final VoidCallback onTap;
  final IconData? icon;

  /// Affiche une croix d'effacement quand renseigné.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.accent : AppColors.textMuted;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: active ? AppColors.accentSoft : AppColors.bgElevated,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: active ? AppColors.accent.withValues(alpha: 0.4) : AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: color),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
              if (onClear != null) ...[
                const SizedBox(width: AppSpacing.xs),
                Tooltip(
                  message: AppTexts.dateRangeClear,
                  child: GestureDetector(
                    onTap: onClear,
                    child: Icon(Icons.close_rounded, size: 14, color: color),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
