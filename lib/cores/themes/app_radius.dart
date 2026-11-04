import 'package:flutter/material.dart';

class AppRadius {
  AppRadius._();

  /// Barres fines (jauges, progression).
  static const double xs = 2;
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
