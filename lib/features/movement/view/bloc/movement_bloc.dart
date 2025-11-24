import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/movement/controller/movement_controller.dart';

part 'movement_event.dart';
part 'movement_state.dart';

class MovementBloc extends Bloc<MovementEvent, MovementState> {
  final MovementController _controller;

  MovementBloc(this._controller) : super(MovementInitial()) {
    on<MovementInit>(_onInit);
    on<MovementRefresh>(_onRefresh);
    on<MovementStore>(_onStore);
    on<MovementDelete>(_onDelete);
    on<MovementRefreshProduct>(_onProductRefresh);
    on<MovementExportExcel>(_onExportExcel);
  }

  Future<void> _onInit(MovementInit event, Emitter emit) async {
    try {
      emit(MovementLoad());
      final movements = await _controller.getAllByProduct(event.productId);
      final product = await _controller.getProduct(event.productId);
      emit(MovementProvideData(movements, product));
    } on CustomException catch (e) {
      emit(MovementFail(e.message));
    }
  }

  Future<void> _onRefresh(MovementRefresh event, Emitter emit) async {
    try {
      emit(MovementLoad());
      final movements = await _controller.getAllByProduct(event.productId);
      final product = await _controller.getProduct(event.productId);
      emit(MovementProvideData(movements, product));
    } on CustomException catch (e) {
      emit(MovementFail(e.message));
    }
  }

  Future<void> _onProductRefresh(MovementRefreshProduct event, Emitter emit) async {
    try {
      emit(MovementProductLoad());
      final product = await _controller.getProduct(event.productId);
      emit(MovementProvideProduct(product));
    } on CustomException catch (e) {
      emit(MovementFail(e.message));
    }
  }

  Future<void> _onStore(MovementStore event, Emitter emit) async {
    try {
      emit(MovementProcess());

      final type = event.data['type'];
      final movement = Movement.fromMap(event.data);

      if (type == 'entrée') {
        await _controller.add(movement);
      } else {
        await _controller.remove(movement);
      }

      emit(MovementSuccess());
    } on CustomException catch (e) {
      emit(MovementFail(e.message));
    }
  }

  Future<void> _onDelete(MovementDelete event, Emitter emit) async {
    try {
      emit(MovementProcess());
      await _controller.delete(event.id);
      emit(MovementSuccess());
    } on CustomException catch (e) {
      emit(MovementFail(e.message));
    }
  }

  Future<void> _onExportExcel(MovementExportExcel event, Emitter emit) async {
    try {
      emit(MovementProcess());

      final product = event.product;
      final movements = event.movements;
      await _controller.exportExcel(movements: movements, product: product);

      emit(MovementExportSuccess());
    } on CustomException catch (e) {
      emit(MovementFail(e.message));
    }
  }
}
