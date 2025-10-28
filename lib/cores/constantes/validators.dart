class Validators {
  static bool matchDate(String value) {
    final regex = RegExp(r"^\d{2}/\d{2}/\d{4}$");
    return regex.hasMatch(value);
  }
}
