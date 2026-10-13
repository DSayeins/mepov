/// Levée quand une sortie de stock dépasse la quantité disponible.
class InsufficientStockException implements Exception {
  const InsufficientStockException(this.available);

  /// Quantité en stock au moment de la sortie.
  final int available;

  @override
  String toString() => 'InsufficientStockException(available: $available)';
}
