import 'package:flutter/material.dart';

// ─────────────────────────────────────────────
//  MEPOV — Design System v2.1
//  Thème: Dark Precision
//  Police: Sora + JetBrainsMono
//  Usage: Desktop POS First
// ─────────────────────────────────────────────

// ─── COULEURS ────────────────────────────────

class AppColors {
  AppColors._();

  // Backgrounds
  static const Color bgBase = Color(0xFF0F1117);
  static const Color bgSurface = Color(0xFF171B26);
  static const Color bgElevated = Color(0xFF1E2333);
  static const Color bgHover = Color(0xFF252A3A);

  // Accent principal
  static const Color accent = Color(0xFF4F8EF7);
  static const Color accentSoft = Color(0x1F4F8EF7);
  static const Color accentGlow = Color(0x594F8EF7);

  // Sémantiques
  static const Color success = Color(0xFF34C984);
  static const Color successSoft = Color(0x1F34C984);
  static const Color warning = Color(0xFFF7A94F);
  static const Color warningSoft = Color(0x1FF7A94F);
  static const Color danger = Color(0xFFF75F5F);
  static const Color dangerSoft = Color(0x1FF75F5F);
  static const Color info = Color(0xFF5F8EF7);
  static const Color infoSoft = Color(0x1F5F8EF7);

  // Accent secondaire (gradients)
  static const Color gradientSecondary = Color(0xFF2E5C9A);

  // Couleurs additionnelles
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldSoft = Color(0x1F10B981);

  // Textes
  static const Color textPrimary = Color(0xFFEDF0F7);
  static const Color textSecondary = Color(0xFF8892A4);
  static const Color textMuted = Color(0xFF4D5568);
  static const Color textInverse = Colors.white;

  // Bordures & Diviseurs
  static const Color border = Color(0x0FFFFFFF);
  static const Color borderStrong = Color(0x1FFFFFFF);
  static const Color divider = Color(0x0DFFFFFF);

  // Ombres
  static const Color shadow = Color(0xFF000000);

  // ✅ withValues au lieu de withOpacity
  static Color shadowOverlay(double opacity) => shadow.withValues(alpha: opacity);
  static Color overlay(Color base, double opacity) => base.withValues(alpha: opacity);

  // Light mode (réservé usage futur)
  static const Color bgBaseLight = Color(0xFFF8FAFC);
  static const Color bgSurfaceLight = Color(0xFFFFFFFF);
  static const Color bgElevatedLight = Color(0xFFF1F5F9);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textMutedLight = Color(0xFF94A3B8);
  static const Color borderLight = Color(0x1E293B20);

  static bool isDarkMode = true;
}

// ─── ESPACEMENTS ─────────────────────────────

class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double h1 = 32;
  static const double h2 = 48;

  static EdgeInsets cardPadding = const EdgeInsets.all(AppSpacing.lg);
  static EdgeInsets densePadding = const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm);

  static SizedBox sectionGap = const SizedBox(height: AppSpacing.xl);
  static SizedBox smallGap = const SizedBox(height: AppSpacing.md);
}

// ─── BORDER RADIUS ───────────────────────────

class AppRadius {
  AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double full = 100;

  static BorderRadius get small => BorderRadius.circular(sm);
  static BorderRadius get medium => BorderRadius.circular(md);
  static BorderRadius get large => BorderRadius.circular(lg);
  static BorderRadius get xLarge => BorderRadius.circular(xl);
  static BorderRadius get xxLarge => BorderRadius.circular(xxl);
  static BorderRadius get pill => BorderRadius.circular(full);

  static RoundedRectangleBorder get inputBorder => RoundedRectangleBorder(borderRadius: small);
  static RoundedRectangleBorder get cardBorder => RoundedRectangleBorder(borderRadius: large);
}

// ─── TYPOGRAPHIE ─────────────────────────────

class AppTextStyles {
  AppTextStyles._();

  static const String fontFamily = 'Sora';
  static const String fontFamilyMono = 'JetBrainsMono';

  // ─── HEADINGS ──────────────────────────────
  static const TextStyle h1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.96,
    color: AppColors.textPrimary,
    height: 1.2,
  );

  static const TextStyle h2 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.44,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  static const TextStyle h3 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.16,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  // ─── BODY TEXT ─────────────────────────────
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.6,
  );

  static const TextStyle bodyStrong = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.6,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
    height: 1.5,
  );

  // ─── LABELS & BADGES ───────────────────────
  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.44,
    color: AppColors.textSecondary,
  );

  static const TextStyle badge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.4,
    height: 1.4,
  );

  // ─── BUTTONS ───────────────────────────────
  static TextStyle button({double fontSize = 14, FontWeight weight = FontWeight.w600, Color? color}) => TextStyle(
    fontFamily: fontFamily,
    fontSize: fontSize,
    fontWeight: weight,
    color: color,
    height: 1,
    letterSpacing: 0.2,
  );

  static const TextStyle buttonPrimary = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1,
  );

  static TextStyle buttonOutlined(Color textColor) =>
      TextStyle(fontFamily: fontFamily, fontSize: 14, fontWeight: FontWeight.w600, color: textColor, height: 1);

  // ─── AMOUNTS & NUMBERS (Monospace) ─────────
  static const TextStyle amount = TextStyle(
    fontFamily: fontFamilyMono,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.accent,
    height: 1.4,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle amountLarge = TextStyle(
    fontFamily: fontFamilyMono,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.72,
    color: AppColors.textPrimary,
    height: 1.2,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle amountSmall = TextStyle(
    fontFamily: fontFamilyMono,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // ─── STATUS & TREND ────────────────────────
  static TextStyle status(Color color) =>
      TextStyle(fontFamily: fontFamily, fontSize: 11, fontWeight: FontWeight.w700, color: color, height: 1.4);

  static TextStyle trend(bool isPositive) => TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: isPositive ? AppColors.success : AppColors.danger,
    height: 1,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // ─── UTILITAIRES ───────────────────────────
  static TextStyle withColor(TextStyle base, Color color) => base.copyWith(color: color);

  static TextStyle amountColored(Color color) => amount.copyWith(color: color);

  static TextStyle bold(TextStyle base) => base.copyWith(fontWeight: FontWeight.w700);

  // ✅ withValues au lieu de withOpacity
  static TextStyle disabled(TextStyle base) =>
      base.copyWith(color: AppColors.textMuted.withValues(alpha: 0.6), fontWeight: FontWeight.w400);

  static TextStyle get link => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.accent,
    decoration: TextDecoration.none,
  );

  static TextStyle get placeholder =>
      const TextStyle(fontFamily: fontFamily, fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.textMuted);

  static TextStyle get error =>
      const TextStyle(fontFamily: fontFamily, fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.danger);

  static TextStyle get success =>
      const TextStyle(fontFamily: fontFamily, fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.success);
}

// ─── THEME PRINCIPAL ─────────────────────────

ThemeData appTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.bgBase,
    fontFamily: AppTextStyles.fontFamily,

    colorScheme: const ColorScheme.dark(
      primary: AppColors.accent,
      primaryContainer: AppColors.accentSoft,
      secondary: AppColors.success,
      tertiary: AppColors.warning,
      error: AppColors.danger,
      surface: AppColors.bgSurface,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: AppColors.textPrimary,
      onError: Colors.white,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bgSurface,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: AppTextStyles.h3,
      iconTheme: IconThemeData(color: AppColors.textSecondary),
      surfaceTintColor: Colors.transparent,
      shape: Border(bottom: BorderSide(color: AppColors.border)),
    ),

    cardTheme: CardThemeData(
      color: AppColors.bgSurface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.large,
        side: const BorderSide(color: AppColors.border),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.small),
        textStyle: AppTextStyles.button(),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        backgroundColor: AppColors.bgElevated,
        side: const BorderSide(color: AppColors.borderStrong),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.small),
        textStyle: AppTextStyles.buttonOutlined(AppColors.textPrimary),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.textSecondary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.small),
        textStyle: AppTextStyles.button(fontSize: 13, weight: FontWeight.w500).copyWith(color: AppColors.textSecondary),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.bgElevated,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: AppRadius.small,
        borderSide: const BorderSide(color: AppColors.borderStrong),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.small,
        borderSide: const BorderSide(color: AppColors.borderStrong),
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
      hintStyle: AppTextStyles.placeholder,
      labelStyle: AppTextStyles.label,
      floatingLabelStyle: AppTextStyles.label.copyWith(color: AppColors.accent),
      errorStyle: AppTextStyles.error,
    ),

    dividerTheme: const DividerThemeData(color: AppColors.divider, thickness: 1, space: 1),

    dataTableTheme: DataTableThemeData(
      headingRowColor: WidgetStateProperty.all(AppColors.bgElevated),
      dataRowColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.hovered)) return AppColors.bgHover;
        return Colors.transparent;
      }),
      headingTextStyle: AppTextStyles.label.copyWith(fontSize: 10, letterSpacing: 0.8),
      dataTextStyle: AppTextStyles.body.copyWith(fontSize: 13),
      dividerThickness: 1,
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: AppRadius.large,
        border: Border.all(color: AppColors.border),
      ),
    ),

    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: AppColors.bgBase,
      selectedIconTheme: const IconThemeData(color: AppColors.accent),
      unselectedIconTheme: const IconThemeData(color: AppColors.textMuted),
      selectedLabelTextStyle: AppTextStyles.label.copyWith(color: AppColors.accent),
      unselectedLabelTextStyle: AppTextStyles.label,
      indicatorColor: AppColors.accentSoft,
      indicatorShape: RoundedRectangleBorder(borderRadius: AppRadius.small),
      elevation: 0,
      labelType: NavigationRailLabelType.all,
    ),

    chipTheme: ChipThemeData(
      backgroundColor: AppColors.bgElevated,
      selectedColor: AppColors.accentSoft,
      labelStyle: AppTextStyles.badge.copyWith(color: AppColors.textSecondary),
      side: const BorderSide(color: AppColors.borderStrong),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.pill),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    ),

    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.bgElevated,
      contentTextStyle: AppTextStyles.bodyStrong.copyWith(fontSize: 13),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.medium),
      behavior: SnackBarBehavior.floating,
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.bgSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.large,
        side: const BorderSide(color: AppColors.borderStrong),
      ),
      titleTextStyle: AppTextStyles.h3,
      contentTextStyle: AppTextStyles.body,
    ),

    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.accent;
        return Colors.transparent;
      }),
      checkColor: WidgetStateProperty.all(Colors.white),
      side: const BorderSide(color: AppColors.borderStrong, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),

    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.accent;
        return AppColors.borderStrong;
      }),
    ),

    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.accent;
        return AppColors.textMuted;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.accentSoft;
        return AppColors.border;
      }),
    ),

    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(AppColors.borderStrong),
      trackColor: WidgetStateProperty.all(AppColors.bgElevated),
      radius: const Radius.circular(4),
      thickness: WidgetStateProperty.all(4),
    ),

    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: AppRadius.small,
        border: Border.all(color: AppColors.borderStrong),
      ),
      textStyle: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary, fontSize: 11),
      waitDuration: const Duration(milliseconds: 400),
    ),

    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.accent,
      circularTrackColor: AppColors.border,
      linearTrackColor: AppColors.border,
    ),

    textTheme: const TextTheme(
      displayLarge: AppTextStyles.h1,
      displayMedium: AppTextStyles.h2,
      displaySmall: AppTextStyles.h3,
      titleLarge: AppTextStyles.h3,
      titleMedium: AppTextStyles.bodyStrong,
      bodyLarge: AppTextStyles.body,
      bodyMedium: AppTextStyles.body,
      bodySmall: AppTextStyles.bodySmall,
      labelSmall: AppTextStyles.label,
    ),
  );
}

// ─────────────────────────────────────────────
//  WIDGETS UTILITAIRES
// ─────────────────────────────────────────────

// ── Badge de statut ──

enum AppStatus { paid, partial, unpaid, alert }

class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge(this.status, {super.key});
  final AppStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      AppStatus.paid => ('Payé', AppColors.successSoft, AppColors.success),
      AppStatus.partial => ('Partiel', AppColors.warningSoft, AppColors.warning),
      AppStatus.unpaid => ('Impayé', AppColors.dangerSoft, AppColors.danger),
      AppStatus.alert => ('Alerte', AppColors.dangerSoft, AppColors.danger),
    };

    // ✅ DecoratedBox + Padding au lieu de Container
    return DecoratedBox(
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.pill),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(label, style: AppTextStyles.badge.copyWith(color: fg)),
      ),
    );
  }
}

// ── KPI Card ──

class AppKpiCard extends StatelessWidget {
  const AppKpiCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    this.subtitle,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    // ✅ DecoratedBox + Padding au lieu de Container
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: AppRadius.large,
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ligne colorée en haut
            DecoratedBox(
              decoration: BoxDecoration(color: accentColor, borderRadius: BorderRadius.circular(2)),
              child: const SizedBox(height: 2, width: 32),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Icône
            DecoratedBox(
              decoration: BoxDecoration(color: AppColors.accentSoft, borderRadius: AppRadius.small),
              child: SizedBox(
                width: 36,
                height: 36,
                child: Center(child: Icon(icon, color: accentColor, size: 18)),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            Text(label, style: AppTextStyles.label),
            const SizedBox(height: AppSpacing.xs),
            Text(value, style: AppTextStyles.amountLarge),

            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(subtitle!, style: AppTextStyles.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Boutons sémantiques helpers ──

class AppButton {
  static ButtonStyle success() => ElevatedButton.styleFrom(
    backgroundColor: AppColors.successSoft,
    foregroundColor: AppColors.success,
    elevation: 0,
    side: const BorderSide(color: Color(0x3334C984)),
    shape: RoundedRectangleBorder(borderRadius: AppRadius.small),
    textStyle: AppTextStyles.button(),
  );

  static ButtonStyle danger() => ElevatedButton.styleFrom(
    backgroundColor: AppColors.dangerSoft,
    foregroundColor: AppColors.danger,
    elevation: 0,
    side: const BorderSide(color: Color(0x33F75F5F)),
    shape: RoundedRectangleBorder(borderRadius: AppRadius.small),
    textStyle: AppTextStyles.button(),
  );

  static ButtonStyle warning() => ElevatedButton.styleFrom(
    backgroundColor: AppColors.warningSoft,
    foregroundColor: AppColors.warning,
    elevation: 0,
    side: const BorderSide(color: Color(0x33F7A94F)),
    shape: RoundedRectangleBorder(borderRadius: AppRadius.small),
    textStyle: AppTextStyles.button(),
  );

  static ButtonStyle minimal({Color? foregroundColor}) => TextButton.styleFrom(
    foregroundColor: foregroundColor ?? AppColors.textSecondary,
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
    textStyle: AppTextStyles.link,
  );
}

// ── Separator utilitaire ─────────────────────

class AppDivider extends StatelessWidget {
  const AppDivider({super.key, this.height = 1, this.color, this.indent = 0, this.endIndent = 0});

  final double height;
  final Color? color;
  final double indent;
  final double endIndent;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: height,
      thickness: 1,
      color: color ?? AppColors.divider,
      indent: indent,
      endIndent: endIndent,
    );
  }
}

// ── Spacer sémantique ────────────────────────

class AppGap extends StatelessWidget {
  const AppGap({super.key, this.size = AppSpacing.md});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(height: size);
}

class AppHGap extends StatelessWidget {
  const AppHGap({super.key, this.size = AppSpacing.md});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(width: size);
}
