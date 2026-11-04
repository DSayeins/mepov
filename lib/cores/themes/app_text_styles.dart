import 'package:flutter/material.dart';
import 'package:mepov/cores/themes/app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  /// Police principale, appliquée par `AppTheme.light` : les styles ci-dessous en héritent.
  static const String fontFamily = 'Sora';
  static const String fontFamilyMono = 'JetBrainsMono';

  // ─────────────────────────────────────────────
  //  DISPLAY
  // ─────────────────────────────────────────────

  static const TextStyle display = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
    height: 1.2,
  );

  /// Grand titre d'accueil (première configuration), sur fond sombre.
  static const TextStyle displayHero = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w700,
    color: AppColors.textInverse,
    letterSpacing: -1.5,
    height: 1.1,
  );

  static const TextStyle displaySm = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.3,
    height: 1.2,
  );

  // ─────────────────────────────────────────────
  //  TITRES
  // ─────────────────────────────────────────────

  // Échelle des titres 24 / 20 / 16 (rapport ≈ 1,2) : titre d'écran, de section, de panneau.
  static const TextStyle h1 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  static const TextStyle h2 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  static const TextStyle h3 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  // ─────────────────────────────────────────────
  //  CORPS
  // ─────────────────────────────────────────────

  static const TextStyle body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static const TextStyle bodySm = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  // ─────────────────────────────────────────────
  //  LÉGENDE & CAPTION
  // ─────────────────────────────────────────────

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
    height: 1.4,
  );

  static const TextStyle captionMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  // ─────────────────────────────────────────────
  //  LABEL & BOUTON
  // ─────────────────────────────────────────────

  static const TextStyle label = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    letterSpacing: 0.1,
  );

  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textInverse,
    letterSpacing: 0.2,
  );

  static const TextStyle buttonSm = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.textInverse,
    letterSpacing: 0.2,
  );

  // ─────────────────────────────────────────────
  //  INPUT
  // ─────────────────────────────────────────────

  static const TextStyle input = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static const TextStyle inputHint = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
    height: 1.5,
  );

  /// Saisie d'une valeur technique (jeton d'API) : chasse fixe.
  static const TextStyle inputMono = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static const TextStyle inputLabel = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  // ─────────────────────────────────────────────
  //  UTILITAIRES
  // ─────────────────────────────────────────────

  /// Pastille et petit libellé (type de vente, mois d'un axe) ; couleur selon l'usage.
  static const TextStyle badge = TextStyle(fontSize: 10, fontWeight: FontWeight.w600);

  /// Libellé en capitales d'un en-tête de tableau ou d'une carte d'indicateur (texte passé en majuscules
  /// par l'appelant).
  static const TextStyle columnLabel = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: AppColors.textMuted,
    letterSpacing: 0.8,
  );

  static const TextStyle overline = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: AppColors.textMuted,
    letterSpacing: 0.8,
  );

  static const TextStyle mono = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    fontFamily: 'monospace',
    height: 1.5,
  );

  // ─────────────────────────────────────────────
  //  MONTANTS
  // ─────────────────────────────────────────────

  static const TextStyle amount = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: -0.2,
  );

  static const TextStyle amountXs = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    letterSpacing: 0.3,
  );

  /// Total à payer de la caisse : chiffre principal de l'écran.
  static const TextStyle amountTotal = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontSize: 30,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );

  // ─────────────────────────────────────────────
  //  BARRE LATÉRALE (fond sombre)
  // ─────────────────────────────────────────────

  static const TextStyle navLogo = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w800,
    color: AppColors.sidebarTextActive,
    letterSpacing: -0.5,
  );

  static const TextStyle navBrand = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: AppColors.sidebarTextActive,
    letterSpacing: 3,
  );

  static const TextStyle navSection = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.sidebarSectionTitle,
    letterSpacing: 1.5,
  );

  /// Entrée de navigation ; couleur et graisse selon l'état (active, survol).
  static const TextStyle navItem = TextStyle(fontSize: 13, color: AppColors.sidebarText);

  static const TextStyle navBadge = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: AppColors.sidebarTextActive,
  );
}

/// Taille adaptée à l'écran (facteur de la caisse, borné entre 0,8 et 1,2) sans quitter les jetons :
/// `AppTextStyles.label.scaled(scale)`.
extension ScaledTextStyle on TextStyle {
  TextStyle scaled(double factor) => copyWith(fontSize: (fontSize ?? 14) * factor);
}
