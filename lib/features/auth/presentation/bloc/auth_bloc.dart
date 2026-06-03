import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/credential.dart';
import 'package:mepov/features/auth/domain/usecases/check_session_usecase.dart';
import 'package:mepov/features/auth/domain/usecases/login_usecase.dart';
import 'package:mepov/features/auth/domain/usecases/logout_usecase.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final CheckSessionUsecase _checkSessionUsecase;
  final LoginUsecase _loginUsecase;
  final LogoutUsecase _logoutUsecase;

  AuthBloc({
    required CheckSessionUsecase checkSessionUsecase,
    required LoginUsecase loginUsecase,
    required LogoutUsecase logoutUsecase,
  })  : _checkSessionUsecase = checkSessionUsecase,
        _loginUsecase = loginUsecase,
        _logoutUsecase = logoutUsecase,
        super(AuthInitial()) {
    on<AuthInitEvent>(_onInit);
    on<LoginRequested>(_onLoginRequested);
    on<LogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onInit(AuthInitEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await _checkSessionUsecase();
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (hasSession) => emit(hasSession ? AuthAuthenticated() : AuthUnauthenticated()),
    );
  }

  Future<void> _onLoginRequested(LoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await _loginUsecase(event.credential);
    result.fold(
      (failure) {
        if (failure is ValidationFailure) {
          emit(AuthFailure(failure.message, errors: failure.errors));
        } else {
          emit(AuthFailure(failure.message));
        }
      },
      (_) => emit(AuthAuthenticated()),
    );
  }

  Future<void> _onLogoutRequested(LogoutRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await _logoutUsecase();
    result.fold((failure) => emit(AuthFailure(failure.message)), (_) => emit(AuthUnauthenticated()));
  }
}
