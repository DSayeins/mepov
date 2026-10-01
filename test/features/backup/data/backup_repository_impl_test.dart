import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/backup_exception.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/features/backup/data/datasource/backup_local_datasource.dart';
import 'package:mepov/features/backup/data/repository/backup_repository_impl.dart';
import 'package:mepov/features/backup/data/service/backup_picker_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockDatasource extends Mock implements BackupLocalDatasource {}

class _MockPicker extends Mock implements BackupPickerService {}

void main() {
  late _MockDatasource datasource;
  late _MockPicker picker;
  late BackupRepositoryImpl repository;

  setUp(() {
    datasource = _MockDatasource();
    picker = _MockPicker();
    repository = BackupRepositoryImpl(datasource, picker);
  });

  Failure? failureOf<T>(Either<Failure, T> result) => result.fold((f) => f, (_) => null);

  group('createBackup', () {
    test('retourne null sans rien écrire si l\'utilisateur annule', () async {
      when(() => picker.pickSaveLocation()).thenAnswer((_) async => null);
      expect(await repository.createBackup(), const Right<Failure, String?>(null));
      verifyNever(() => datasource.exportTo(any()));
    });

    test('exporte vers le chemin choisi', () async {
      when(() => picker.pickSaveLocation()).thenAnswer((_) async => r'D:\copie.db');
      when(() => datasource.exportTo(any())).thenAnswer((_) async {});
      expect(await repository.createBackup(), const Right<Failure, String?>(r'D:\copie.db'));
      verify(() => datasource.exportTo(r'D:\copie.db')).called(1);
    });

    test('retourne DatabaseFailure si l\'écriture échoue', () async {
      when(() => picker.pickSaveLocation()).thenAnswer((_) async => r'E:\cle.db');
      when(() => datasource.exportTo(any())).thenThrow(const FileSystemException('disque plein'));
      expect(failureOf(await repository.createBackup()), isA<DatabaseFailure>());
    });
  });

  group('prepareRestore', () {
    test('utilise le chemin fourni sans ouvrir le sélecteur', () async {
      when(() => datasource.validate(any())).thenAnswer((_) async {});
      expect(await repository.prepareRestore(path: r'C:\auto.db'), const Right<Failure, String?>(r'C:\auto.db'));
      verifyNever(() => picker.pickBackupFile());
    });

    test('retourne null si l\'utilisateur annule le sélecteur', () async {
      when(() => picker.pickBackupFile()).thenAnswer((_) async => null);
      expect(await repository.prepareRestore(), const Right<Failure, String?>(null));
      verifyNever(() => datasource.validate(any()));
    });

    test('fichier invalide → ValidationFailure avec le message dédié', () async {
      when(() => picker.pickBackupFile()).thenAnswer((_) async => r'C:\photo.db');
      when(() => datasource.validate(any()))
          .thenThrow(const InvalidBackupException(InvalidBackupReason.notDatabase));
      final failure = failureOf(await repository.prepareRestore());
      expect(failure, isA<ValidationFailure>());
      expect(failure!.message, AppTexts.backupInvalidFile);
    });

    test('tables manquantes → message fichier invalide', () async {
      when(() => datasource.validate(any()))
          .thenThrow(const InvalidBackupException(InvalidBackupReason.missingTables));
      expect(failureOf(await repository.prepareRestore(path: 'x.db'))!.message, AppTexts.backupInvalidFile);
    });

    test('version plus récente → message dédié', () async {
      when(() => datasource.validate(any()))
          .thenThrow(const InvalidBackupException(InvalidBackupReason.newerVersion));
      expect(failureOf(await repository.prepareRestore(path: 'x.db'))!.message, AppTexts.backupNewerVersion);
    });
  });

  test('stageRestore retourne DatabaseFailure si la copie échoue', () async {
    when(() => datasource.stageRestore(any())).thenThrow(const FileSystemException('accès refusé'));
    expect(failureOf(await repository.stageRestore('x.db')), isA<DatabaseFailure>());
  });

  test('getAutoBackups retourne DatabaseFailure en cas d\'erreur', () async {
    when(() => datasource.getAutoBackups()).thenThrow(const FileSystemException('illisible'));
    expect(failureOf(await repository.getAutoBackups()), isA<DatabaseFailure>());
  });
}
