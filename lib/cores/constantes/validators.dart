class Validators {
  static bool matchDate(String value) {
    final regex = RegExp(r"^\d{2}/\d{2}/\d{4}$");
    return regex.hasMatch(value);
  }

  static bool isPhoneNumber(String value) {
    final regex = RegExp(r"^(?:\+227|00227)?\s*(?:\d\s*){8}");
    return regex.hasMatch(value);
  }
}
