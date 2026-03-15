// ─────────────────────────────────────────────
//  app_topbar.dart
//  Topbar contextuelle — à inclure dans chaque page
// ─────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/themes/app_theme.dart';

// ─────────────────────────────────────────────
//  APP TOPBAR
// ─────────────────────────────────────────────

class AppTopbar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopbar({super.key, required this.title, this.breadcrumb, this.action, this.onAction, this.trailing});

  final String title;
  final String? breadcrumb;
  final String? action;
  final VoidCallback? onAction;
  final List<Widget>? trailing;

  @override
  Size get preferredSize => const Size.fromHeight(58);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      // ✅ AppSpacing.xl = 20, AppSpacing.xxl = 24 → on utilise 24 pour cohérence
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      decoration: const BoxDecoration(
        color: AppColors.bgBase,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          // ── Titre + breadcrumb ─────────────────
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.h3.copyWith(fontSize: 16)),
              if (breadcrumb != null) ...[const SizedBox(height: 2), Text(breadcrumb!, style: AppTextStyles.bodySmall)],
            ],
          ),

          const Spacer(),

          // ── Barre de recherche ─────────────────
          const _SearchBox(),
          const SizedBox(width: AppSpacing.sm),

          // ── Trailing ──────────────────────────
          if (trailing != null) ...[...trailing!, const SizedBox(width: AppSpacing.sm)],

          // ── Bouton export ──────────────────────
          _TopbarButton(icon: FontAwesomeIcons.fileArrowDown, label: 'Exporter', onTap: () {}),

          // ── Bouton action principal ────────────
          if (action != null) ...[
            const SizedBox(width: AppSpacing.sm),
            _TopbarActionButton(label: action!, onTap: onAction),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  WIDGETS TOPBAR
// ─────────────────────────────────────────────

class _SearchBox extends StatelessWidget {
  const _SearchBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      height: 34,
      // ✅ AppSpacing.md = 12
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        // ✅ AppRadius.sm = 8
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Row(
        children: [
          Icon(FontAwesomeIcons.magnifyingGlass, size: 11, color: AppColors.textMuted),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: TextField(
              style: AppTextStyles.body.copyWith(fontSize: 12),
              decoration: InputDecoration(
                hintText: 'Rechercher…',
                hintStyle: AppTextStyles.body.copyWith(fontSize: 12),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopbarButton extends StatelessWidget {
  const _TopbarButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      // ✅ AppRadius.sm = 8
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        height: 34,
        // ✅ AppSpacing.sm = 8, AppSpacing.md = 12 → on utilise 12 pour le padding horizontal
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: AppColors.borderStrong),
        ),
        child: Row(
          children: [
            Icon(icon, size: 11, color: AppColors.textSecondary),
            const SizedBox(width: AppSpacing.xs),
            Text(
              label,
              // ✅ AppTextStyles.label + ajustements mineurs
              style: AppTextStyles.label.copyWith(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopbarActionButton extends StatelessWidget {
  const _TopbarActionButton({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      // ✅ AppRadius.sm = 8
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 34,
        // ✅ AppSpacing.md = 12, on utilise 16 pour un peu plus d'air
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          // ✅ AppColors.accentGlow pour l'ombre (déjà dans app_theme.dart)
          boxShadow: [BoxShadow(color: AppColors.accentGlow, blurRadius: 12, offset: const Offset(0, 3))],
        ),
        child: Center(
          child: Text(
            label,
            // ✅ AppTextStyles.button() pour cohérence
            style: AppTextStyles.button(fontSize: 12, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
