import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/sync/sync_result.dart';
import 'package:mepov/features/sync/domain/usecases/sync_data.dart';

part 'sync_event.dart';
part 'sync_state.dart';

class SyncBloc extends Bloc<SyncEvent, SyncState> {
  SyncBloc({required SyncData syncData})
      : _syncData = syncData,
        super(SyncInitial()) {
    on<SyncRequested>(_onSyncRequested);
  }

  final SyncData _syncData;

  Future<void> _onSyncRequested(
    SyncRequested event,
    Emitter<SyncState> emit,
  ) async {
    emit(SyncInProgress());
    final result = await _syncData();
    // Un refus du serveur ou un serveur non atteint arrive comme un résultat : sans ce test, il
    // s'afficherait en succès.
    result.fold(
      (failure) => emit(SyncFailure(failure.message)),
      (syncResult) => switch (syncResult) {
        SyncResult(:final issue?) => emit(SyncFailure(issue.message)),
        SyncResult(:final unreachable?) => emit(SyncFailure(unreachable.message)),
        _ => emit(SyncSuccess(syncResult)),
      },
    );
    await Future.delayed(const Duration(seconds: 3));
    emit(SyncInitial());
  }
}
