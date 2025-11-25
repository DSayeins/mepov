import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/auth/controller/auth_controller.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthController _controller;

  AuthBloc(this._controller) : super(AuthInitial()) {
    on<AuthInit>(_onInit);
    on<AuthLogin>(_onLogin);
    on<AuthLogout>(_onLogout);
  }

  Future<void> _onInit(AuthInit event, Emitter<AuthState> emit) async {
    try {
      emit(AuthLoading());
      final user = await _controller.initializeUser();
      emit(AuthAuthenticated(user));
    } on CustomException catch (e) {
      emit(AuthFailure(error: e.message));
    }
  }

  Future<void> _onLogin(AuthLogin event, Emitter<AuthState> emit) async {
    try {
      emit(AuthProcess());
      final user = await _controller.login(event.credentials);
      emit(AuthAuthenticated(user));
    } on CustomException catch (e) {
      emit(AuthFailure(error: e.message));
    }
  }

  Future<void> _onLogout(AuthLogout event, Emitter<AuthState> emit) async {
    try {
      emit(AuthLoading());
      await _controller.logout(event.id);
      emit(AuthUnauthicated());
    } on CustomException catch (e) {
      emit(AuthFailure(error: e.message));
    }
  }
}
