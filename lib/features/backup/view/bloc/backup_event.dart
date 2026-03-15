part of 'backup_bloc.dart';

sealed class BackupEvent extends Equatable {
  const BackupEvent();
  @override
  List<Object?> get props => [];
}

/// Charge la configuration sauvegardée.
final class BackupInit extends BackupEvent {
  const BackupInit();
}

/// Met à jour le dossier de destination.
final class BackupSetFolder extends BackupEvent {
  const BackupSetFolder(this.folderPath);
  final String folderPath;
  @override
  List<Object?> get props => [folderPath];
}

/// Déclenche une sauvegarde manuelle immédiate.
final class BackupRun extends BackupEvent {
  const BackupRun();
}

/// Vérifie et déclenche la sauvegarde automatique si nécessaire.
final class BackupAutoCheck extends BackupEvent {
  const BackupAutoCheck();
}
