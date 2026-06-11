import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/features/client/domain/usecases/create_client.dart';
import 'package:mepov/features/client/domain/usecases/delete_client.dart';
import 'package:mepov/features/client/domain/usecases/get_clients.dart';
import 'package:mepov/features/client/domain/usecases/update_client.dart';

part 'client_event.dart';
part 'client_state.dart';

class ClientBloc extends Bloc<ClientEvent, ClientState> {
  ClientBloc({
    required GetClients getClients,
    required CreateClient createClient,
    required UpdateClient updateClient,
    required DeleteClient deleteClient,
  }) : _getClients = getClients,
       _createClient = createClient,
       _updateClient = updateClient,
       _deleteClient = deleteClient,
       super(ClientInitial()) {
    on<LoadClientsRequested>(_onLoad);
    on<CreateClientRequested>(_onCreate);
    on<UpdateClientRequested>(_onUpdate);
    on<DeleteClientRequested>(_onDelete);
  }

  final GetClients _getClients;
  final CreateClient _createClient;
  final UpdateClient _updateClient;
  final DeleteClient _deleteClient;

  Future<void> _onLoad(LoadClientsRequested event, Emitter<ClientState> emit) async {
    emit(ClientLoading());
    final result = await _getClients();
    result.fold((failure) => emit(ClientFailure(failure.message)), (clients) => emit(ClientLoaded(clients)));
  }

  Future<void> _onCreate(CreateClientRequested event, Emitter<ClientState> emit) async {
    emit(ClientLoading());
    final result = await _createClient(event.client);
    result.fold((failure) => emit(ClientFailure(failure.message)), (_) => add(const LoadClientsRequested()));
  }

  Future<void> _onUpdate(UpdateClientRequested event, Emitter<ClientState> emit) async {
    emit(ClientLoading());
    final result = await _updateClient(event.client);
    result.fold((failure) => emit(ClientFailure(failure.message)), (_) => add(const LoadClientsRequested()));
  }

  Future<void> _onDelete(DeleteClientRequested event, Emitter<ClientState> emit) async {
    emit(ClientLoading());
    final result = await _deleteClient(event.id);
    result.fold((failure) => emit(ClientFailure(failure.message)), (_) => add(const LoadClientsRequested()));
  }
}
