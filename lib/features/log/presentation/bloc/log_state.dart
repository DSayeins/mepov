part of 'log_bloc.dart';

abstract class LogState extends Equatable {
  const LogState();
  @override
  List<Object?> get props => [];
}

class LogInitial extends LogState {
  const LogInitial();
}

class LogLoading extends LogState {
  const LogLoading();
}

class LogLoaded extends LogState {
  const LogLoaded(this.logs);
  final List<ActivityLog> logs;
  @override
  List<Object?> get props => [logs];
}

class LogFailure extends LogState {
  const LogFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
