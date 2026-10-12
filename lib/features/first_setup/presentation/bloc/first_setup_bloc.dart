import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/server.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/features/first_setup/domain/usecases/create_admin_user.dart';
import 'package:mepov/features/first_setup/domain/usecases/mark_configured.dart';
import 'package:mepov/features/first_setup/domain/usecases/save_server.dart';
import 'package:mepov/features/first_setup/domain/usecases/save_shop.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';

part 'first_setup_event.dart';
part 'first_setup_state.dart';

class FirstSetupBloc extends Bloc<FirstSetupEvent, FirstSetupState> {
  FirstSetupBloc({
    required CreateAdminUser createAdminUser,
    required SaveServer saveServer,
    required SaveShop saveShop,
    required MarkConfigured markConfigured,
    required ActivityLogService activityLogService,
  }) : _createAdminUser = createAdminUser,
       _activityLogService = activityLogService,
       _saveServer = saveServer,
       _saveShop = saveShop,
       _markConfigured = markConfigured,
       super(FirstSetupInitial()) {
    on<FirstSetupUserSubmitted>(_onUserSubmitted);
    on<FirstSetupServerSubmitted>(_onServerSubmitted);
    on<FirstSetupShopSubmitted>(_onShopSubmitted);
  }

  final CreateAdminUser _createAdminUser;
  final SaveServer _saveServer;
  final SaveShop _saveShop;
  final MarkConfigured _markConfigured;
  final ActivityLogService _activityLogService;

  Future<void> _onUserSubmitted(
    FirstSetupUserSubmitted event,
    Emitter<FirstSetupState> emit,
  ) async {
    emit(FirstSetupLoading());
    final result = await _createAdminUser(name: event.name, username: event.username, password: event.password);
    result.fold(
      (failure) => emit(FirstSetupFailure(failure.message)),
      (_)       => emit(FirstSetupUserCreated()),
    );
  }

  Future<void> _onServerSubmitted(
    FirstSetupServerSubmitted event,
    Emitter<FirstSetupState> emit,
  ) async {
    emit(FirstSetupLoading());
    final result = await _saveServer(event.server);
    result.fold(
      (failure) => emit(FirstSetupFailure(failure.message)),
      (_)       => emit(FirstSetupServerCreated()),
    );
  }

  Future<void> _onShopSubmitted(
    FirstSetupShopSubmitted event,
    Emitter<FirstSetupState> emit,
  ) async {
    emit(FirstSetupLoading());
    final saveResult = await _saveShop(event.shop);
    if (saveResult.isLeft()) {
      return saveResult.fold(
        (failure) => emit(FirstSetupFailure(failure.message)),
        (_)       => null,
      );
    }
    final markResult = await _markConfigured();
    markResult.fold(
      (failure) => emit(FirstSetupFailure(failure.message)),
      (_) {
        // Aucun utilisateur connecté à ce stade : l'entrée n'a pas d'auteur.
        _activityLogService.log(ActivityAction.firstSetupCompleted, details: event.shop.name);
        emit(FirstSetupComplete());
      },
    );
  }
}
