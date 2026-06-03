part of 'server_bloc.dart';

sealed class ServerState extends Equatable {
  const ServerState();

  @override
  List<Object> get props => [];
}

final class ServerInitial extends ServerState {}

final class ServerLoading extends ServerState {}

final class ServerLoaded extends ServerState {
  const ServerLoaded(this.servers);

  final List<Server> servers;

  @override
  List<Object> get props => [servers];
}

final class ServerFailure extends ServerState {
  const ServerFailure(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}
