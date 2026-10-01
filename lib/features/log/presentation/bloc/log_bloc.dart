import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/features/log/domain/models/activity_log.dart';
import 'package:mepov/features/log/domain/usecases/get_activity_logs.dart';

part 'log_event.dart';
part 'log_state.dart';

class LogBloc extends Bloc<LogEvent, LogState> {
  LogBloc({required GetActivityLogs getActivityLogs})
      : _getActivityLogs = getActivityLogs,
        super(const LogInitial()) {
    on<LoadLogsRequested>(_onLoad);
  }

  final GetActivityLogs _getActivityLogs;

  Future<void> _onLoad(LoadLogsRequested event, Emitter<LogState> emit) async {
    emit(const LogLoading());
    try {
      final logs = await _getActivityLogs();
      emit(LogLoaded(logs));
    } catch (_) {
      emit(const LogFailure('Impossible de charger les journaux.'));
    }
  }
}
