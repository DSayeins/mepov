// ─────────────────────────────────────────────
//  CUSTOM EXCEPTION
// ─────────────────────────────────────────────

class CustomException implements Exception {
  const CustomException({required this.message, this.stackTrace, this.cause});

  /// Message lisible destiné à l'UI ou aux logs.
  final String message;

  /// Stack trace originale préservée depuis le site de l'erreur.
  final StackTrace? stackTrace;

  /// Exception originale (optionnelle) pour le debugging.
  final Object? cause;

  // ── Factory : wrapping d'une erreur inconnue ──
  factory CustomException.from(Object error, [StackTrace? stack]) {
    if (error is CustomException) return error;
    final raw = error.toString();
    return CustomException(
      message: raw.startsWith('Exception: ') ? raw.substring(11) : raw,
      stackTrace: stack,
      cause: error,
    );
  }

  @override
  String toString() => 'CustomException: $message';
}
