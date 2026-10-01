import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/backup/domain/models/backup_file.dart';

abstract class BackupRepository {
  /// Demande un emplacement puis sauvegarde. `Right(null)` si l'utilisateur annule.
  Future<Either<Failure, String?>> createBackup();

  /// Sauvegarde automatique avec rotation. Retourne le chemin créé.
  Future<Either<Failure, String>> createAutoBackup();

  Future<Either<Failure, List<BackupFile>>> getAutoBackups();

  /// Valide [path], ou un fichier choisi par l'utilisateur si [path] est null.
  /// Retourne le chemin validé, `Right(null)` si l'utilisateur annule.
  Future<Either<Failure, String?>> prepareRestore({String? path});

  /// Place [path] en attente de restauration au prochain démarrage.
  Future<Either<Failure, Unit>> stageRestore(String path);
}
