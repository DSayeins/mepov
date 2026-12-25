import 'package:flutter/material.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

class AppTheme {
  AppTheme._();

  /// Boutons, fenêtres et messages : leur style remplace le style ambiant, police comprise ; elle doit y
  /// être indiquée.
  static TextStyle _withFont(TextStyle style) => style.copyWith(fontFamily: AppTextStyles.fontFamily);

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    // Appliquée aussi au textTheme ci-dessous ; tout texte sans police explicite l'hérite.
    fontFamily: AppTextStyles.fontFamily,
    scaffoldBackgroundColor: AppColors.bgBase,
    colorScheme: const ColorScheme.light(
      primary: AppColors.accent,
      secondary: AppColors.gradientSecondary,
      surface: AppColors.bgSurface,
      error: AppColors.danger,
      onPrimary: AppColors.textInverse,
      onSecondary: AppColors.textInverse,
      onSurface: AppColors.textPrimary,
      onError: AppColors.textInverse,
    ),

    // ── AppBar ──
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.bgSurface,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: _withFont(AppTextStyles.h2),
    ),

    // ── Card ──
    cardTheme: CardThemeData(
      color: AppColors.bgSurface,
      elevation: 0,
      shape: AppRadius.cardBorder,
      margin: EdgeInsets.zero,
    ),

    // ── Input ──
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.bgElevated,
      hintStyle: AppTextStyles.inputHint,
      labelStyle: AppTextStyles.inputLabel,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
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
      errorBorder: OutlineInputBorder(
        borderRadius: AppRadius.small,
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: AppRadius.small,
        borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
      ),
    ),

    // ── FilledButton ── (bouton d'action principal de l'app ; sans thème, pilule Material 3)
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.textInverse,
        textStyle: _withFont(AppTextStyles.button),
        // Marges par défaut de Material 3 (pas de marge verticale) : les boutons de hauteur fixe, comme
        // Valider de la caisse (32 px sur petit écran), ne rognent pas leur libellé.
        shape: RoundedRectangleBorder(borderRadius: AppRadius.small),
      ),
    ),

    // ── TextButton ──
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accent,
        textStyle: _withFont(AppTextStyles.bodyMedium),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.small),
      ),
    ),

    // ── OutlinedButton ──
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.accent,
        textStyle: _withFont(AppTextStyles.button),
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.small),
      ),
    ),

    // ── Divider ──
    dividerTheme: const DividerThemeData(color: AppColors.divider, thickness: 1, space: 1),

    // ── ListTile ──
    listTileTheme: const ListTileThemeData(
      tileColor: AppColors.bgSurface,
      textColor: AppColors.textPrimary,
      iconColor: AppColors.textSecondary,
      contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
    ),

    // ── Chip ──
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.bgElevated,
      labelStyle: AppTextStyles.caption,
      side: const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.pill),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
    ),

    // ── Dialog ──
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.bgSurface,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.large),
      titleTextStyle: _withFont(AppTextStyles.h2),
      contentTextStyle: _withFont(AppTextStyles.body),
    ),

    // ── SnackBar ──
    // Même base que `context.showSnackBar` (fond blanc, texte principal), pour une barre sans type.
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.bgSurface,
      contentTextStyle: _withFont(AppTextStyles.bodySm).copyWith(color: AppColors.textPrimary),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.small),
    ),

    // ── Textes globaux ──
    textTheme: const TextTheme(
      displayLarge: AppTextStyles.display,
      displayMedium: AppTextStyles.displaySm,
      headlineLarge: AppTextStyles.h1,
      headlineMedium: AppTextStyles.h2,
      headlineSmall: AppTextStyles.h3,
      bodyLarge: AppTextStyles.body,
      bodyMedium: AppTextStyles.bodySm,
      labelLarge: AppTextStyles.label,
      labelSmall: AppTextStyles.caption,
    ),
  );
}
