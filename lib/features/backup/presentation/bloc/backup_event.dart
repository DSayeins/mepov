part of 'backup_bloc.dart';

sealed class BackupEvent extends Equatable {
  const BackupEvent();
  @override
  List<Object?> get props => [];
}

final class LoadAutoBackupsRequested extends BackupEvent {
  const LoadAutoBackupsRequested();
}

final class CreateBackupRequested extends BackupEvent {
  const CreateBackupRequested();
}

/// [path] null : l'utilisateur choisit le fichier dans le sélecteur.
final class RestoreRequested extends BackupEvent {
  const RestoreRequested({this.path});
  final String? path;
  @override
  List<Object?> get props => [path];
}

final class RestoreConfirmed extends BackupEvent {
  const RestoreConfirmed(this.path);
  final String path;
  @override
  List<Object?> get props => [path];
}
