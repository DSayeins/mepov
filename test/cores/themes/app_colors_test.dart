import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/themes/app_colors.dart';

/// Rapport de contraste WCAG entre deux couleurs (1 à 21).
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (light, dark) = la > lb ? (la, lb) : (lb, la);
  return (light + 0.05) / (dark + 0.05);
}

void main() {
  // Teintes pleines : texte blanc dessus (boutons), ou texte coloré sur fond blanc (montants, statuts).
  const solid = {
    'accent': AppColors.accent,
    'success': AppColors.success,
    'warning': AppColors.warning,
    'danger': AppColors.danger,
    'textMuted': AppColors.textMuted,
  };

  for (final MapEntry(key: name, value: color) in solid.entries) {
    test('$name : contraste d\'au moins 4,5:1 avec le blanc (WCAG AA)', () {
      expect(contrast(color, Colors.white), greaterThanOrEqualTo(4.5));
    });
  }
}
