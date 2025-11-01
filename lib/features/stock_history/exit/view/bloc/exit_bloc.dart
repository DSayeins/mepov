import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/exit.dart';
import 'package:mepov/features/stock_history/exit/controller/exit_controller.dart';

part 'exit_event.dart';
part 'exit_state.dart';

class ExitBloc extends Bloc<ExitEvent, ExitState> {
  List<Exit> exits = [];

  final ExitController _controller;

  ExitBloc(this._controller) : super(ExitInitial()) {
    on<ExitInit>(_onInit);
    on<ExitDelete>(_onDelete);
  }

  Future<void> _onInit(ExitInit event, Emitter emit) async {
    try {
      emit(ExitLoad());
      exits = await _controller.getAllByStock(event.stockId);
      emit(ExitProvideData(exits));
    } on CustomException catch (e) {
      emit(ExitFail(e.message));
    }
  }

  Future<void> _onDelete(ExitDelete event, Emitter emit) async {
    try {
      emit(ExitLoad());
      await _controller.delete(event.id);
      emit(ExitSuccess());
    } on CustomException catch (e) {
      emit(ExitFail(e.message));
    }
  }
}
