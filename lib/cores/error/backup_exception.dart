/// Raison pour laquelle un fichier ne peut pas être restauré.
enum InvalidBackupReason { notDatabase, missingTables, newerVersion }

/// Levée quand un fichier choisi n'est pas une sauvegarde Mepov restaurable.
class InvalidBackupException implements Exception {
  const InvalidBackupException(this.reason);

  final InvalidBackupReason reason;

  @override
  String toString() => 'InvalidBackupException($reason)';
}
