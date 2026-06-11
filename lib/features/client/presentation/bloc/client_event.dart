part of 'client_bloc.dart';

sealed class ClientEvent extends Equatable {
  const ClientEvent();

  @override
  List<Object> get props => [];
}

final class LoadClientsRequested extends ClientEvent {
  const LoadClientsRequested();
}

final class CreateClientRequested extends ClientEvent {
  const CreateClientRequested(this.client);

  final Client client;

  @override
  List<Object> get props => [client];
}

final class UpdateClientRequested extends ClientEvent {
  const UpdateClientRequested(this.client);

  final Client client;

  @override
  List<Object> get props => [client];
}

final class DeleteClientRequested extends ClientEvent {
  const DeleteClientRequested(this.id);

  final String id;

  @override
  List<Object> get props => [id];
}
