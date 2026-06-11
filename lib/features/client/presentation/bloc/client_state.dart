part of 'client_bloc.dart';

sealed class ClientState extends Equatable {
  const ClientState();

  @override
  List<Object> get props => [];
}

final class ClientInitial extends ClientState {}

final class ClientLoading extends ClientState {}

final class ClientLoaded extends ClientState {
  const ClientLoaded(this.clients);

  final List<Client> clients;

  @override
  List<Object> get props => [clients];
}

final class ClientOperationSuccess extends ClientState {
  const ClientOperationSuccess(this.clients);

  final List<Client> clients;

  @override
  List<Object> get props => [clients];
}

final class ClientFailure extends ClientState {
  const ClientFailure(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}
