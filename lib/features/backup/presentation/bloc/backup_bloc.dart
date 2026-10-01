import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/features/backup/domain/models/backup_file.dart';
import 'package:mepov/features/backup/domain/usecases/create_backup.dart';
import 'package:mepov/features/backup/domain/usecases/get_auto_backups.dart';
import 'package:mepov/features/backup/domain/usecases/prepare_restore.dart';
import 'package:mepov/features/backup/domain/usecases/stage_restore.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';

part 'backup_event.dart';
part 'backup_state.dart';

class BackupBloc extends Bloc<BackupEvent, BackupState> {
  BackupBloc({
    required CreateBackup createBackup,
    required GetAutoBackups getAutoBackups,
    required PrepareRestore prepareRestore,
    required StageRestore stageRestore,
    required ActivityLogService activityLogService,
  }) : _createBackup = createBackup,
       _getAutoBackups = getAutoBackups,
       _prepareRestore = prepareRestore,
       _stageRestore = stageRestore,
       _activityLogService = activityLogService,
       super(const BackupInitial()) {
    on<LoadAutoBackupsRequested>(_onLoad);
    on<CreateBackupRequested>(_onCreate);
    on<RestoreRequested>(_onRestoreRequested);
    on<RestoreConfirmed>(_onRestoreConfirmed);
  }

  final CreateBackup _createBackup;
  final GetAutoBackups _getAutoBackups;
  final PrepareRestore _prepareRestore;
  final StageRestore _stageRestore;
  final ActivityLogService _activityLogService;

  Future<void> _onLoad(LoadAutoBackupsRequested event, Emitter<BackupState> emit) async {
    emit(const BackupLoading());
    final result = await _getAutoBackups();
    result.fold(
      (failure) => emit(BackupLoadFailure(failure.message)),
      (backups) => emit(BackupLoaded(backups)),
    );
  }

  Future<void> _onCreate(CreateBackupRequested event, Emitter<BackupState> emit) async {
    emit(const BackupProcessing());
    final result = await _createBackup();
    result.fold(
      (failure) => emit(BackupFailure(failure.message)),
      (path) {
        if (path == null) return emit(const BackupIdle());
        _activityLogService.log(ActivityAction.backupCreated, details: path);
        emit(BackupCreated(path));
      },
    );
  }

  Future<void> _onRestoreRequested(RestoreRequested event, Emitter<BackupState> emit) async {
    emit(const BackupProcessing());
    final result = await _prepareRestore(path: event.path);
    result.fold(
      (failure) => emit(BackupFailure(failure.message)),
      (path) => emit(path == null ? const BackupIdle() : BackupRestoreReady(path)),
    );
  }

  Future<void> _onRestoreConfirmed(RestoreConfirmed event, Emitter<BackupState> emit) async {
    emit(const BackupProcessing());
    final result = await _stageRestore(event.path);
    result.fold(
      (failure) => emit(BackupFailure(failure.message)),
      (_) => emit(const BackupRestoreStaged()),
    );
  }
}
