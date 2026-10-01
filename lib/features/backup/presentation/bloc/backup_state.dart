part of 'backup_bloc.dart';

sealed class BackupState extends Equatable {
  const BackupState();
  @override
  List<Object?> get props => [];
}

final class BackupInitial extends BackupState {
  const BackupInitial();
}

/// Chargement de la liste des sauvegardes automatiques.
final class BackupLoading extends BackupState {
  const BackupLoading();
}

final class BackupLoaded extends BackupState {
  const BackupLoaded(this.backups);
  final List<BackupFile> backups;
  @override
  List<Object?> get props => [backups];
}

final class BackupLoadFailure extends BackupState {
  const BackupLoadFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

/// Sauvegarde ou restauration en cours : les boutons sont désactivés.
final class BackupProcessing extends BackupState {
  const BackupProcessing();
}

/// Action annulée par l'utilisateur.
final class BackupIdle extends BackupState {
  const BackupIdle();
}

final class BackupCreated extends BackupState {
  const BackupCreated(this.path);
  final String path;
  @override
  List<Object?> get props => [path];
}

/// Fichier validé, en attente de confirmation.
final class BackupRestoreReady extends BackupState {
  const BackupRestoreReady(this.path);
  final String path;
  @override
  List<Object?> get props => [path];
}

/// Fichier placé en attente : l'application doit redémarrer.
final class BackupRestoreStaged extends BackupState {
  const BackupRestoreStaged();
}

final class BackupFailure extends BackupState {
  const BackupFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
