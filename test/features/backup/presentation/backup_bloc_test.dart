import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/backup/domain/models/backup_file.dart';
import 'package:mepov/features/backup/domain/usecases/create_backup.dart';
import 'package:mepov/features/backup/domain/usecases/get_auto_backups.dart';
import 'package:mepov/features/backup/domain/usecases/prepare_restore.dart';
import 'package:mepov/features/backup/domain/usecases/stage_restore.dart';
import 'package:mepov/features/backup/presentation/bloc/backup_bloc.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockCreateBackup extends Mock implements CreateBackup {}

class _MockGetAutoBackups extends Mock implements GetAutoBackups {}

class _MockPrepareRestore extends Mock implements PrepareRestore {}

class _MockStageRestore extends Mock implements StageRestore {}

class _MockActivityLog extends Mock implements ActivityLogService {}

void main() {
  late _MockCreateBackup createBackup;
  late _MockGetAutoBackups getAutoBackups;
  late _MockPrepareRestore prepareRestore;
  late _MockStageRestore stageRestore;
  late _MockActivityLog activityLog;

  setUpAll(() => registerFallbackValue(ActivityAction.login));

  setUp(() {
    createBackup = _MockCreateBackup();
    getAutoBackups = _MockGetAutoBackups();
    prepareRestore = _MockPrepareRestore();
    stageRestore = _MockStageRestore();
    activityLog = _MockActivityLog();
    when(() => activityLog.log(any(), details: any(named: 'details'))).thenAnswer((_) async {});
  });

  BackupBloc buildBloc() => BackupBloc(
    createBackup: createBackup,
    getAutoBackups: getAutoBackups,
    prepareRestore: prepareRestore,
    stageRestore: stageRestore,
    activityLogService: activityLog,
  );

  final backup = BackupFile(path: r'C:\auto\mepov_20261001_180000.db', createdAt: DateTime(2026, 10, 1, 18), sizeBytes: 2048);

  blocTest<BackupBloc, BackupState>(
    'charge la liste des sauvegardes automatiques',
    build: buildBloc,
    setUp: () => when(() => getAutoBackups()).thenAnswer((_) async => Right([backup])),
    act: (bloc) => bloc.add(const LoadAutoBackupsRequested()),
    expect: () => [const BackupLoading(), BackupLoaded([backup])],
  );

  blocTest<BackupBloc, BackupState>(
    'échec de chargement → BackupLoadFailure',
    build: buildBloc,
    setUp: () => when(() => getAutoBackups()).thenAnswer((_) async => const Left(DatabaseFailure())),
    act: (bloc) => bloc.add(const LoadAutoBackupsRequested()),
    expect: () => [const BackupLoading(), BackupLoadFailure(const DatabaseFailure().message)],
  );

  blocTest<BackupBloc, BackupState>(
    'sauvegarde manuelle réussie → BackupCreated et journalisation',
    build: buildBloc,
    setUp: () => when(() => createBackup()).thenAnswer((_) async => const Right(r'D:\copie.db')),
    act: (bloc) => bloc.add(const CreateBackupRequested()),
    expect: () => [const BackupProcessing(), const BackupCreated(r'D:\copie.db')],
    verify: (_) => verify(() => activityLog.log(ActivityAction.backupCreated, details: r'D:\copie.db')).called(1),
  );

  blocTest<BackupBloc, BackupState>(
    'sauvegarde annulée → BackupIdle sans journalisation',
    build: buildBloc,
    setUp: () => when(() => createBackup()).thenAnswer((_) async => const Right(null)),
    act: (bloc) => bloc.add(const CreateBackupRequested()),
    expect: () => [const BackupProcessing(), const BackupIdle()],
    verify: (_) => verifyNever(() => activityLog.log(any(), details: any(named: 'details'))),
  );

  blocTest<BackupBloc, BackupState>(
    'sauvegarde en échec → BackupFailure',
    build: buildBloc,
    setUp: () => when(() => createBackup()).thenAnswer((_) async => const Left(DatabaseFailure())),
    act: (bloc) => bloc.add(const CreateBackupRequested()),
    expect: () => [const BackupProcessing(), BackupFailure(const DatabaseFailure().message)],
  );

  blocTest<BackupBloc, BackupState>(
    'restauration : fichier valide → BackupRestoreReady',
    build: buildBloc,
    setUp: () => when(() => prepareRestore(path: any(named: 'path'))).thenAnswer((_) async => const Right(r'C:\client.db')),
    act: (bloc) => bloc.add(const RestoreRequested()),
    expect: () => [const BackupProcessing(), const BackupRestoreReady(r'C:\client.db')],
  );

  blocTest<BackupBloc, BackupState>(
    'restauration : sélecteur annulé → BackupIdle',
    build: buildBloc,
    setUp: () => when(() => prepareRestore(path: any(named: 'path'))).thenAnswer((_) async => const Right(null)),
    act: (bloc) => bloc.add(const RestoreRequested()),
    expect: () => [const BackupProcessing(), const BackupIdle()],
  );

  blocTest<BackupBloc, BackupState>(
    'restauration : fichier invalide → BackupFailure avec le message du Failure',
    build: buildBloc,
    setUp: () => when(() => prepareRestore(path: any(named: 'path')))
        .thenAnswer((_) async => const Left(ValidationFailure(message: 'invalide'))),
    act: (bloc) => bloc.add(const RestoreRequested(path: r'C:\x.db')),
    expect: () => [const BackupProcessing(), const BackupFailure('invalide')],
    verify: (_) => verify(() => prepareRestore(path: r'C:\x.db')).called(1),
  );

  blocTest<BackupBloc, BackupState>(
    'confirmation → BackupRestoreStaged',
    build: buildBloc,
    setUp: () => when(() => stageRestore(any())).thenAnswer((_) async => const Right(unit)),
    act: (bloc) => bloc.add(const RestoreConfirmed(r'C:\client.db')),
    expect: () => [const BackupProcessing(), const BackupRestoreStaged()],
  );

  blocTest<BackupBloc, BackupState>(
    'confirmation en échec → BackupFailure',
    build: buildBloc,
    setUp: () => when(() => stageRestore(any())).thenAnswer((_) async => const Left(DatabaseFailure())),
    act: (bloc) => bloc.add(const RestoreConfirmed(r'C:\client.db')),
    expect: () => [const BackupProcessing(), BackupFailure(const DatabaseFailure().message)],
  );
}
