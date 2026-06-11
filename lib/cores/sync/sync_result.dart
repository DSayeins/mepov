class SyncResult {
  const SyncResult({
    required this.synced,
    required this.failed,
    required this.pending,
  });

  /// Nombre d'entrées synchronisées avec succès.
  final int synced;

  /// Nombre d'entrées en erreur API (conflit, validation…).
  final int failed;

  /// Nombre d'entrées encore en attente (réseau indisponible ou erreurs).
  final int pending;

  bool get allSynced => pending == 0 && failed == 0;

  @override
  String toString() => 'SyncResult(synced: $synced, failed: $failed, pending: $pending)';
}
