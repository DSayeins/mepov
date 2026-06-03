import 'package:flutter/material.dart';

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
