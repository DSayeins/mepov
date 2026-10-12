part of 'log_bloc.dart';

sealed class LogState extends Equatable {
  const LogState();
  @override
  List<Object?> get props => [];
}

final class LogInitial extends LogState {
  const LogInitial();
}

final class LogLoading extends LogState {
  const LogLoading();
}

final class LogLoaded extends LogState {
  const LogLoaded(this.logs);
  final List<ActivityLog> logs;
  @override
  List<Object?> get props => [logs];
}

final class LogFailure extends LogState {
  const LogFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
