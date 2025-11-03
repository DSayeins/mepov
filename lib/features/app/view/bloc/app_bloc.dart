import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/features/app/controller/app_controller.dart';

part 'app_event.dart';
part 'app_state.dart';

class AppBloc extends Bloc<AppEvent, AppState> {
  final AppController _controller;

  AppBloc(this._controller) : super(AppInitial()) {
    on<AppInit>(_onInit);
  }

  Future<void> _onInit(AppInit event, Emitter emit) async {
    try {
      emit(AppLoad());
      await _controller.setCashier();
      emit(AppSuccess());
    } on CustomException catch (e) {
      emit(AppFail(e.message));
    }
  }
}
