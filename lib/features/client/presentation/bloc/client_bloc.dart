import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/features/client/domain/usecases/create_client.dart';
import 'package:mepov/features/client/domain/usecases/delete_client.dart';
import 'package:mepov/features/client/domain/usecases/get_clients.dart';
import 'package:mepov/features/client/domain/usecases/update_client.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';

part 'client_event.dart';
part 'client_state.dart';

class ClientBloc extends Bloc<ClientEvent, ClientState> {
  ClientBloc({
    required GetClients getClients,
    required CreateClient createClient,
    required UpdateClient updateClient,
    required DeleteClient deleteClient,
    required ActivityLogService activityLogService,
  }) : _getClients = getClients,
       _createClient = createClient,
       _updateClient = updateClient,
       _deleteClient = deleteClient,
       _activityLogService = activityLogService,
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
  final ActivityLogService _activityLogService;

  Future<void> _onLoad(LoadClientsRequested event, Emitter<ClientState> emit) async {
    emit(ClientLoading());
    final result = await _getClients();
    result.fold((failure) => emit(ClientFailure(failure.message)), (clients) => emit(ClientLoaded(clients)));
  }

  Future<void> _onCreate(CreateClientRequested event, Emitter<ClientState> emit) async {
    emit(ClientLoading());
    final result = await _createClient(event.client);
    result.fold((failure) => emit(ClientFailure(failure.message)), (_) {
      _activityLogService.log(ActivityAction.clientCreated, details: event.client.name);
      emit(ClientOperationSuccess());
    });
  }

  Future<void> _onUpdate(UpdateClientRequested event, Emitter<ClientState> emit) async {
    emit(ClientLoading());
    final result = await _updateClient(event.client);
    result.fold((failure) => emit(ClientFailure(failure.message)), (_) {
      _activityLogService.log(ActivityAction.clientUpdated, details: event.client.name);
      emit(ClientOperationSuccess());
    });
  }

  Future<void> _onDelete(DeleteClientRequested event, Emitter<ClientState> emit) async {
    // Nom relevé avant la suppression, pour le journal.
    final current = state;
    final name = current is ClientLoaded ? current.clients.where((c) => c.id == event.id).firstOrNull?.name : null;

    final result = await _deleteClient(event.id);
    result.fold((failure) => emit(ClientFailure(failure.message)), (_) {
      _activityLogService.log(ActivityAction.clientDeleted, details: name);
      emit(ClientOperationSuccess());
    });
  }
}
