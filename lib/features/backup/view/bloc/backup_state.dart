part of 'backup_bloc.dart';

sealed class BackupState extends Equatable {
  const BackupState(this.config);
  final BackupConfig config;
  @override
  List<Object?> get props => [config];
}

/// État initial avant le chargement de la config.
final class BackupInitial extends BackupState {
  const BackupInitial() : super(const BackupConfig());
}

/// Config chargée, prêt à l'emploi.
final class BackupLoaded extends BackupState {
  const BackupLoaded(super.config);
}

/// Sauvegarde en cours.
final class BackupRunning extends BackupState {
  const BackupRunning(super.config);
}

/// Sauvegarde terminée avec succès.
final class BackupSuccess extends BackupState {
  const BackupSuccess(super.config, this.filePath);
  final String filePath;
  @override
  List<Object?> get props => [config, filePath];
}

/// Erreur lors de la sauvegarde.
final class BackupError extends BackupState {
  const BackupError(super.config, this.message);
  final String message;
  @override
  List<Object?> get props => [config, message];
}
