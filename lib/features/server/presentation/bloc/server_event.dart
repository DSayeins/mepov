part of 'server_bloc.dart';

sealed class ServerEvent extends Equatable {
  const ServerEvent();

  @override
  List<Object> get props => [];
}

final class LoadServersRequested extends ServerEvent {
  const LoadServersRequested();
}

final class AddServerRequested extends ServerEvent {
  const AddServerRequested(this.server);

  final Server server;

  @override
  List<Object> get props => [server];
}

final class ActivateServerRequested extends ServerEvent {
  const ActivateServerRequested(this.id);

  final int id;

  @override
  List<Object> get props => [id];
}

final class UpdateServerRequested extends ServerEvent {
  const UpdateServerRequested(this.server);

  final Server server;

  @override
  List<Object> get props => [server];
}

final class DeleteServerRequested extends ServerEvent {
  const DeleteServerRequested(this.id);

  final int id;

  @override
  List<Object> get props => [id];
}
