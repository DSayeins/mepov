import 'package:flutter/services.dart';

// ─────────────────────────────────────────────
//  CURRENCY INPUT FORMATTER
// ─────────────────────────────────────────────

/// Formate la saisie en montant : `1 234 567`.
/// Accepte uniquement des chiffres, insère les espaces automatiquement.
class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return newValue.copyWith(text: '');

    final formatted = _formatCurrency(digits);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  static String _formatCurrency(String digits) {
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}

// ─────────────────────────────────────────────
//  DATE INPUT FORMATTER
// ─────────────────────────────────────────────

/// Formate la saisie en date : `dd/MM/yyyy`.
/// Insère les `/` automatiquement à la 2e et 4e position.
class DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return newValue.copyWith(text: '');

    final formatted = _formatDate(digits.substring(0, digits.length.clamp(0, 8)));
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  static String _formatDate(String digits) {
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i == 2 || i == 4) buffer.write('/');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}

// ─────────────────────────────────────────────
//  PHONE INPUT FORMATTER
// ─────────────────────────────────────────────

// ─────────────────────────────────────────────
//  EMAIL INPUT FORMATTER
// ─────────────────────────────────────────────

/// Convertit la saisie en minuscules et supprime les espaces.
class EmailInputFormatter extends TextInputFormatter {
  static final _allowedChars = RegExp(r'[a-zA-Z0-9._%+\-@]');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final filtered = newValue.text
        .split('')
        .where((c) => _allowedChars.hasMatch(c))
        .join()
        .toLowerCase();

    return newValue.copyWith(
      text: filtered,
      selection: TextSelection.collapsed(offset: filtered.length),
    );
  }
}

// ─────────────────────────────────────────────
//  PHONE INPUT FORMATTER
// ─────────────────────────────────────────────

/// Formate la saisie en numéro de téléphone : `XX XX XX XX XX`.
/// Accepte uniquement des chiffres, insère les espaces automatiquement.
class PhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return newValue.copyWith(text: '');

    final formatted = _formatPhone(digits.substring(0, digits.length.clamp(0, 10)));
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  static String _formatPhone(String digits) {
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 2 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
