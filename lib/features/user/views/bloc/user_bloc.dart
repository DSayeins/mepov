import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/user/controller/user_controller.dart';

part 'user_event.dart';
part 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final UserController _controller;
  UserBloc(this._controller) : super(UserInitial()) {
    on<UserInit>(_onInit);
    on<UserStore>(_onStore);
    on<UserUpdate>(_onUpdate);
    on<UserDelete>(_onDelete);
    on<UserToggleState>(_onToggleState);
  }

  Future<void> _onInit(UserInit event, Emitter<UserState> emit) async {
    try {
      emit(UserLoading());
      final users = await _controller.getAll();
      emit(UserProvideData(users));
    } on CustomException catch (e) {
      emit(UserFailure(e.message));
    }
  }

  Future<void> _onStore(UserStore event, Emitter<UserState> emit) async {
    try {
      emit(UserProcess());
      await _controller.store(event.data);
      emit(UserSuccess());
    } on CustomException catch (e) {
      emit(UserFailure(e.message));
    }
  }

  Future<void> _onUpdate(UserUpdate event, Emitter<UserState> emit) async {
    try {
      emit(UserProcess());
      await _controller.update(event.user);
      emit(UserSuccess());
    } on CustomException catch (e) {
      emit(UserFailure(e.message));
    }
  }

  Future<void> _onDelete(UserDelete event, Emitter<UserState> emit) async {
    try {
      emit(UserProcess());
      await _controller.delete(event.id);
      emit(UserDeleteSuccess());
    } on CustomException catch (e) {
      emit(UserFailure(e.message));
    }
  }

  Future<void> _onToggleState(UserToggleState event, Emitter<UserState> emit) async {
    try {
      emit(UserProcess());
      await _controller.update(event.user.copyWith(state: !event.user.state));
      emit(UserSuccess());
      await _onInit(UserInit(), emit);
    } on CustomException catch (e) {
      emit(UserFailure(e.message));
    }
  }
}
