import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/auth/domain/usecases/authenticate_by_pin.dart';
import 'package:mepov/features/auth/domain/usecases/logout.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required AuthenticateByCredentials authenticateByCredentials,
    required Logout logout,
    required ActivityLogService activityLogService,
  }) : _authenticateByCredentials = authenticateByCredentials,
       _logout = logout,
       _activityLogService = activityLogService,
       super(AuthInitial()) {
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  final AuthenticateByCredentials _authenticateByCredentials;
  final Logout _logout;
  final ActivityLogService _activityLogService;

  Future<void> _onLoginRequested(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await _authenticateByCredentials(event.username, event.password);
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (user) {
        if (user != null) {
          // Nom affiché (comme pour les autres actions) et non l'identifiant de connexion.
          _activityLogService.log(ActivityAction.login, username: user.name, userId: user.id);
          emit(AuthSuccess(user));
        } else {
          emit(const AuthFailure(AppTexts.authError));
        }
      },
    );
  }

  Future<void> _onLogoutRequested(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    _activityLogService.log(ActivityAction.logout);
    await _logout();
    emit(AuthLoggedOut());
  }
}
