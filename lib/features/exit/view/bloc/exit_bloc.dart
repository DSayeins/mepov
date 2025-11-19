import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/exit.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/exit/controller/exit_controller.dart';

part 'exit_event.dart';
part 'exit_state.dart';

class ExitBloc extends Bloc<ExitEvent, ExitState> {
  List<Exit> exits = [];

  final ExitController _controller;

  ExitBloc(this._controller) : super(ExitInitial()) {
    on<ExitInit>(_onInit);
    on<ExitDelete>(_onDelete);
    on<ExitStore>(_onStore);
    on<ExitRefreshProduct>(_onRefreshProduct);
  }

  Future<void> _onInit(ExitInit event, Emitter emit) async {
    try {
      emit(ExitLoad());
      exits = await _controller.getAllByStock(event.productId);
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

  Future<void> _onStore(ExitStore event, Emitter emit) async {
    try {
      emit(ExitProcess());
      await _controller.store(Exit.fromMap(event.data));
      emit(ExitSuccess());
    } on CustomException catch (e) {
      emit(ExitFail(e.message));
    }
  }

  Future<void> _onRefreshProduct(ExitRefreshProduct event, Emitter emit) async {
    try {
      emit(ExitProductLoad());
      final product = await _controller.getProduct(event.productId);
      emit(ExitProvideProduct(product));
    } on CustomException catch (e) {
      emit(ExitFail(e.message));
    }
  }
}
