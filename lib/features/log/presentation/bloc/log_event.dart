part of 'log_bloc.dart';

abstract class LogEvent extends Equatable {
  const LogEvent();
  @override
  List<Object?> get props => [];
}

class LoadLogsRequested extends LogEvent {
  const LoadLogsRequested();
}
