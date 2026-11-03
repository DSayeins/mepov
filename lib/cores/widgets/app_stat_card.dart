import 'package:flutter/material.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

class AppStatCard extends StatefulWidget {
  const AppStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.valueColor,
    this.subtitle,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  /// Couleur du montant ; par défaut celle d'`AppTextStyles.amount`.
  final Color? valueColor;

  /// Précision affichée sous la valeur (ex. : éléments non comptés).
  final String? subtitle;

  /// Écran détaillé de l'indicateur ; carte cliquable (souris, Tab puis Entrée ou Espace) si renseigné,
  /// avec un chevron et une bordure accent au survol ou au focus.
  final VoidCallback? onTap;

  @override
  State<AppStatCard> createState() => _AppStatCardState();
}

class _AppStatCardState extends State<AppStatCard> {
  bool _highlighted = false;

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    final card = _buildCard();
    if (onTap == null) return card;
    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowHoverHighlight: (v) => setState(() => _highlighted = v),
      onShowFocusHighlight: (v) => setState(() => _highlighted = v),
      actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => onTap())},
      child: GestureDetector(onTap: onTap, child: card),
    );
  }

  Widget _buildCard() {
    final w = widget;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: _highlighted ? AppColors.accent : AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: w.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(w.icon, size: 20, color: w.color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  w.label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  w.value,
                  style: AppTextStyles.amount.copyWith(color: w.valueColor),
                  overflow: TextOverflow.ellipsis,
                ),
                if (w.subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(w.subtitle!, style: AppTextStyles.caption, overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
          if (w.onTap != null) const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textMuted),
        ],
      ),
    );
  }
}
