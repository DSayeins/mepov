import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Backgrounds
  static const Color bgBase = Color(0xFFF8FAFC);
  static const Color bgSurface = Color(0xFFFFFFFF);
  static const Color bgElevated = Color(0xFFF1F5F9);
  static const Color bgHover = Color(0xFFE2E8F0);

  // Accent principal et sémantiques : teintes pleines assez foncées pour un texte blanc dessus, ou pour
  // être lues comme texte sur fond blanc (≥ 4,5:1, WCAG AA). Les fonds « soft » gardent les teintes
  // claires d'origine (12 %), pour rester légers.
  static const Color accent = Color(0xFF2563EB); // 5,2:1
  static const Color accentSoft = Color(0x1F4F8EF7);
  static const Color accentGlow = Color(0x594F8EF7);

  // Sémantiques
  static const Color success = Color(0xFF15803D); // 5,0:1
  static const Color successSoft = Color(0x1F34C984);
  static const Color warning = Color(0xFFB45309); // 5,0:1
  static const Color warningSoft = Color(0x1FF7A94F);
  static const Color danger = Color(0xFFDC2626); // 4,8:1
  static const Color dangerSoft = Color(0x1FF75F5F);
  static const Color info = Color(0xFF5F8EF7);
  static const Color infoSoft = Color(0x1F5F8EF7);

  // Accent secondaire (gradients)
  static const Color gradientSecondary = Color(0xFF2E5C9A);

  // Couleurs additionnelles
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldSoft = Color(0x1F10B981);

  // Textes
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B); // 4,8:1 sur blanc
  static const Color textInverse = Colors.white;

  // Bordures & Diviseurs
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderStrong = Color(0xFFCBD5E1);
  static const Color divider = Color(0xFFF1F5F9);

  // Barre latérale (fond sombre ; blancs transparents nommés par usage)
  static const Color sidebarBg = Color(0xFF080C12);
  static const Color sidebarDots = Color(0x08FFFFFF); // 3 %
  static const Color sidebarDivider = Color(0x0FFFFFFF); // 6 %
  static const Color sidebarHover = Color(0x12FFFFFF); // 7 %
  static const Color sidebarSectionTitle = Color(0x80FFFFFF); // 50 % : contraste 5,3:1 sur sidebarBg
  static const Color sidebarLogout = Color(0x59FFFFFF); // 35 %
  static const Color sidebarIcon = Color(0x73FFFFFF); // 45 %
  static const Color sidebarText = Color(0x8CFFFFFF); // 55 %
  static const Color sidebarTextActive = Colors.white;

  // Podium des classements (1er, 2e, 3e) : texte, fond, bordure
  static const Color rankGold = Color(0xFFB8860B);
  static const Color rankGoldSoft = Color(0xFFFFF8E1);
  static const Color rankGoldBorder = Color(0xFFFFD700);
  static const Color rankSilver = Color(0xFF6B7280);
  static const Color rankSilverSoft = Color(0xFFF3F4F6);
  static const Color rankSilverBorder = Color(0xFFC0C0C0);
  static const Color rankBronze = Color(0xFF92400E);
  static const Color rankBronzeSoft = Color(0xFFFFF3E0);
  static const Color rankBronzeBorder = Color(0xFFCD7F32);

  // Ombres
  static const Color shadow = Color(0xFF000000);

  static Color shadowOverlay(double opacity) => shadow.withValues(alpha: opacity);
  static Color overlay(Color base, double opacity) => base.withValues(alpha: opacity);
}
