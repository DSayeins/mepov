import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/services/backup_config.dart';
import 'package:mepov/cores/services/backup_service.dart';

part 'backup_event.dart';
part 'backup_state.dart';

class BackupBloc extends Bloc<BackupEvent, BackupState> {
  BackupBloc(this._service) : super(const BackupInitial()) {
    on<BackupInit>(_onInit);
    on<BackupSetFolder>(_onSetFolder);
    on<BackupRun>(_onRun);
    on<BackupAutoCheck>(_onAutoCheck);
  }

  final BackupService _service;

  Future<void> _onInit(BackupInit event, Emitter emit) async {
    final config = await BackupConfig.load();
    emit(BackupLoaded(config));
  }

  Future<void> _onSetFolder(BackupSetFolder event, Emitter emit) async {
    final updated = state.config.copyWith(folderPath: event.folderPath);
    await updated.save();
    emit(BackupLoaded(updated));
  }

  Future<void> _onRun(BackupRun event, Emitter emit) async {
    final config = state.config;
    if (config.folderPath == null || config.folderPath!.isEmpty) {
      emit(BackupError(config, 'Aucun dossier de destination configuré'));
      return;
    }
    emit(BackupRunning(config));
    try {
      final path = await _service.runBackup(config.folderPath!);
      final updated = config.copyWith(lastBackupAt: DateTime.now());
      await updated.save();
      emit(BackupSuccess(updated, path));
    } catch (e) {
      emit(BackupError(config, e.toString()));
    }
  }

  Future<void> _onAutoCheck(BackupAutoCheck event, Emitter emit) async {
    // Recharger la config pour avoir la date à jour
    final config = await BackupConfig.load();
    if (!config.needsAutoBackup) return;

    try {
      final path = await _service.runBackup(config.folderPath!);
      final updated = config.copyWith(lastBackupAt: DateTime.now());
      await updated.save();
      emit(BackupSuccess(updated, path));
    } catch (e) {
      // Auto-backup silencieux : on ne bloque pas l'app
      final updated = await BackupConfig.load();
      emit(BackupLoaded(updated));
    }
  }
}
