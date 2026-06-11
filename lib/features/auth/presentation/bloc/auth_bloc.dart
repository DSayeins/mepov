import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/auth/domain/usecases/authenticate_by_pin.dart';
import 'package:mepov/features/auth/domain/usecases/logout.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required AuthenticateByPin authenticateByPin, required Logout logout})
    : _authenticateByPin = authenticateByPin,
      _logout = logout,
      super(AuthInitial()) {
    on<AuthPinSubmitted>(_onPinSubmitted);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  final AuthenticateByPin _authenticateByPin;
  final Logout _logout;

  Future<void> _onPinSubmitted(AuthPinSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await _authenticateByPin(event.pin);
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (user) => user != null ? emit(AuthSuccess(user)) : emit(const AuthFailure(AppTexts.pinError)),
    );
  }

  Future<void> _onLogoutRequested(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    await _logout();
    emit(AuthLoggedOut());
  }
}
