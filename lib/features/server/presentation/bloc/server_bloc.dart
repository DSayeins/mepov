import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/server.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/server/domain/usecases/activate_server.dart';
import 'package:mepov/features/server/domain/usecases/add_server.dart';
import 'package:mepov/features/server/domain/usecases/delete_server.dart';
import 'package:mepov/features/server/domain/usecases/get_all_servers.dart';
import 'package:mepov/features/server/domain/usecases/update_server.dart';

part 'server_event.dart';
part 'server_state.dart';

class ServerBloc extends Bloc<ServerEvent, ServerState> {
  ServerBloc({
    required GetAllServers getAllServers,
    required AddServer addServer,
    required UpdateServer updateServer,
    required ActivateServer activateServer,
    required DeleteServer deleteServer,
    required Dio dio,
    required ActivityLogService activityLogService,
  }) : _getAllServers = getAllServers,
       _activityLogService = activityLogService,
       _addServer = addServer,
       _updateServer = updateServer,
       _activateServer = activateServer,
       _deleteServer = deleteServer,
       _dio = dio,
       super(ServerInitial()) {
    on<LoadServersRequested>(_onLoad);
    on<AddServerRequested>(_onAdd);
    on<UpdateServerRequested>(_onUpdate);
    on<ActivateServerRequested>(_onActivate);
    on<DeleteServerRequested>(_onDelete);
  }

  final GetAllServers _getAllServers;
  final AddServer _addServer;
  final UpdateServer _updateServer;
  final ActivateServer _activateServer;
  final DeleteServer _deleteServer;
  final Dio _dio;
  final ActivityLogService _activityLogService;

  /// « Boutique centrale (192.168.1.10) » pour le journal.
  static String _describe(Server s) => '${s.name} (${s.address})';

  /// Serveur relevé dans la liste chargée (activation, suppression).
  Server? _find(int id) {
    final current = state;
    return current is ServerLoaded ? current.servers.where((s) => s.id == id).firstOrNull : null;
  }

  Future<void> _onLoad(LoadServersRequested event, Emitter<ServerState> emit) async {
    emit(ServerLoading());
    final result = await _getAllServers();
    result.fold((failure) => emit(ServerFailure(failure.message)), (servers) => emit(ServerLoaded(servers)));
  }

  Future<void> _onAdd(AddServerRequested event, Emitter<ServerState> emit) async {
    emit(ServerLoading());
    final result = await _addServer(event.server);
    result.fold((failure) => emit(ServerFailure(failure.message)), (_) {
      _activityLogService.log(ActivityAction.serverAdded, details: _describe(event.server));
      add(const LoadServersRequested());
    });
  }

  Future<void> _onUpdate(UpdateServerRequested event, Emitter<ServerState> emit) async {
    emit(ServerLoading());
    final result = await _updateServer(event.server);
    await result.fold(
      (failure) async => emit(ServerFailure(failure.message)),
      (_) async {
        if (event.server.isActive) {
          _dio.options.baseUrl = event.server.baseUrl;
        }
        _activityLogService.log(ActivityAction.serverUpdated, details: _describe(event.server));
        add(const LoadServersRequested());
      },
    );
  }

  Future<void> _onActivate(ActivateServerRequested event, Emitter<ServerState> emit) async {
    final activated = _find(event.id);
    emit(ServerLoading());
    final result = await _activateServer(event.id);
    await result.fold(
      (failure) async => emit(ServerFailure(failure.message)),
      (_) async {
        final serversResult = await _getAllServers();
        serversResult.fold(
          (_) {},
          (servers) {
            final active = servers.where((s) => s.isActive).firstOrNull;
            if (active != null) _dio.options.baseUrl = active.baseUrl;
          },
        );
        _activityLogService.log(ActivityAction.serverActivated, details: activated == null ? null : _describe(activated));
        add(const LoadServersRequested());
      },
    );
  }

  Future<void> _onDelete(DeleteServerRequested event, Emitter<ServerState> emit) async {
    final deleted = _find(event.id);
    emit(ServerLoading());
    final result = await _deleteServer(event.id);
    result.fold((failure) => emit(ServerFailure(failure.message)), (_) {
      _activityLogService.log(ActivityAction.serverDeleted, details: deleted == null ? null : _describe(deleted));
      add(const LoadServersRequested());
    });
  }
}
