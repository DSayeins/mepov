part of 'sync_bloc.dart';

sealed class SyncState extends Equatable {
  const SyncState();

  @override
  List<Object?> get props => [];
}

final class SyncInitial extends SyncState {}

final class SyncInProgress extends SyncState {}

final class SyncSuccess extends SyncState {
  const SyncSuccess(this.result);

  final SyncResult result;

  @override
  List<Object?> get props => [result];
}

final class SyncFailure extends SyncState {
  const SyncFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
