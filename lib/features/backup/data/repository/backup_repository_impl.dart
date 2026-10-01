import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/backup_exception.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/features/backup/data/datasource/backup_local_datasource.dart';
import 'package:mepov/features/backup/data/service/backup_picker_service.dart';
import 'package:mepov/features/backup/domain/models/backup_file.dart';
import 'package:mepov/features/backup/domain/repository/backup_repository.dart';

class BackupRepositoryImpl implements BackupRepository {
  const BackupRepositoryImpl(this._datasource, this._picker);

  final BackupLocalDatasource _datasource;
  final BackupPickerService _picker;

  @override
  Future<Either<Failure, String?>> createBackup() async {
    try {
      final path = await _picker.pickSaveLocation();
      if (path == null) return const Right(null);
      await _datasource.exportTo(path);
      return Right(path);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, String>> createAutoBackup() async {
    try {
      return Right(await _datasource.createAutoBackup());
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, List<BackupFile>>> getAutoBackups() async {
    try {
      return Right(await _datasource.getAutoBackups());
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, String?>> prepareRestore({String? path}) async {
    try {
      final source = path ?? await _picker.pickBackupFile();
      if (source == null) return const Right(null);
      await _datasource.validate(source);
      return Right(source);
    } on InvalidBackupException catch (e) {
      return Left(ValidationFailure(
        message: switch (e.reason) {
          InvalidBackupReason.newerVersion => AppTexts.backupNewerVersion,
          InvalidBackupReason.notDatabase || InvalidBackupReason.missingTables => AppTexts.backupInvalidFile,
        },
      ));
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> stageRestore(String path) async {
    try {
      await _datasource.stageRestore(path);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }
}
