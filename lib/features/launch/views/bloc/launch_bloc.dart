import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/features/launch/controller/launch_controller.dart';

part 'launch_event.dart';
part 'launch_state.dart';

class LaunchBloc extends Bloc<LaunchEvent, LaunchState> {
  final LaunchController _controller;

  LaunchBloc(this._controller) : super(LaunchInitial()) {
    on<LaunchInit>(_onInit);
  }

  Future<void> _onInit(LaunchInit event, Emitter<LaunchState> emit) async {
    try {
      emit(LaunchLoading());

      await _controller.init();

      emit(LaunchSuccess());
    } on CustomException catch (e) {
      emit(LaunchFailure(e.message));
    }
  }
}
