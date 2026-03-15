import 'package:flutter/material.dart';
import 'app_theme.dart';

/// 🎨 Mepov Text Styles Design System
/// Centralise tous les TextStyle de l'application pour garantir cohérence et maintenabilité.
/// Police : Sora | Thème : Dark Mode | Usage : Desktop First
class AppTextStyles {
  const AppTextStyles._();

  // ─────────────────────────────────────────────
  //  TITRES & HEADINGS
  // ─────────────────────────────────────────────

  /// Titre principal de screen (ScreenHeader)
  static const TextStyle heading1 = TextStyle(
    fontFamily: 'Sora',
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    height: 1.3,
    letterSpacing: -0.3,
  );

  /// Sous-titre / Description courte
  static const TextStyle heading2 = TextStyle(
    fontFamily: 'Sora',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  /// Titre de section / Card title
  static const TextStyle heading3 = TextStyle(
    fontFamily: 'Sora',
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  // ─────────────────────────────────────────────
  //  CORPS DE TEXTE
  // ─────────────────────────────────────────────

  /// Texte principal / Contenu standard
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: 'Sora',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  /// Texte secondaire / Métadonnées, labels
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'Sora',
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  /// Texte tertiaire / Placeholder, hints, disabled
  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'Sora',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
    height: 1.4,
  );

  /// Texte micro / Tags, badges, timestamps
  static const TextStyle bodyMicro = TextStyle(
    fontFamily: 'Sora',
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
    height: 1.3,
    letterSpacing: 0.2,
  );

  // ─────────────────────────────────────────────
  //  CHIFFRES & VALEURS (KPIs, Prix, Stats)
  // ─────────────────────────────────────────────

  /// Valeur principale de StatsCard (grand chiffre)
  static const TextStyle displayLarge = TextStyle(
    fontFamily: 'Sora',
    fontSize: 24,
    fontWeight: FontWeight.w900,
    color: AppColors.textPrimary,
    height: 1.2,
    letterSpacing: -0.5,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Valeur secondaire de InfoCard
  static const TextStyle displayMedium = TextStyle(
    fontFamily: 'Sora',
    fontSize: 18,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    height: 1.3,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Prix / Montants dans les listes
  static const TextStyle price = TextStyle(
    fontFamily: 'Sora',
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.4,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // ─────────────────────────────────────────────
  //  BOUTONS & ACTIONS
  // ─────────────────────────────────────────────

  /// Label de bouton - Large (52px height)
  static const TextStyle buttonLarge = TextStyle(
    fontFamily: 'Sora',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1,
    letterSpacing: 0.2,
  );

  /// Label de bouton - Medium (44px height) - DEFAULT
  static const TextStyle buttonMedium = TextStyle(
    fontFamily: 'Sora',
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1,
    letterSpacing: 0.2,
  );

  /// Label de bouton - Small (36px height)
  static const TextStyle buttonSmall = TextStyle(
    fontFamily: 'Sora',
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1,
    letterSpacing: 0.15,
  );

  /// Label de bouton - Outlined variant (texte coloré)
  static TextStyle buttonOutlined(Color textColor) => TextStyle(
    fontFamily: 'Sora',
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: textColor,
    height: 1,
    letterSpacing: 0.2,
  );

  // ─────────────────────────────────────────────
  //  NAVIGATION & BREADCRUMBS
  // ─────────────────────────────────────────────

  /// Breadcrumb - Item normal
  static const TextStyle breadcrumb = TextStyle(
    fontFamily: 'Sora',
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
    height: 1.4,
  );

  /// Breadcrumb - Item actif/current
  static const TextStyle breadcrumbActive = TextStyle(
    fontFamily: 'Sora',
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  // ─────────────────────────────────────────────
  //  ÉTATS & FEEDBACK
  // ─────────────────────────────────────────────

  /// Message d'erreur / alerte
  static const TextStyle error = TextStyle(
    fontFamily: 'Sora',
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.danger,
    height: 1.4,
  );

  /// Message de succès / validation
  static const TextStyle success = TextStyle(
    fontFamily: 'Sora',
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.success,
    height: 1.4,
  );

  /// Trend positive/negative dans StatsCard
  static TextStyle trend(bool isPositive) => TextStyle(
    fontFamily: 'Sora',
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: isPositive ? AppColors.success : AppColors.danger,
    height: 1,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // ─────────────────────────────────────────────
  //  UTILITAIRES
  // ─────────────────────────────────────────────

  /// Applique une couleur custom à un style existant
  static TextStyle withColor(TextStyle base, Color color) => base.copyWith(color: color);

  /// Rend le texte en gras
  static TextStyle bold(TextStyle base) => base.copyWith(fontWeight: FontWeight.w700);

  /// Ajoute un effet de texte désactivé
  static TextStyle disabled(TextStyle base) =>
      base.copyWith(color: AppColors.textMuted.withOpacity(0.6), fontWeight: FontWeight.w400);
}
