import 'package:bloc/bloc.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/features/dashboard/domain/usecases/get_product_out_of_stock.dart';
import 'package:meta/meta.dart';

part 'out_of_stock_event.dart';
part 'out_of_stock_state.dart';

class OutOfStockBloc extends Bloc<OutOfStockEvent, OutOfStockState> {
  final GetProductOutOfStock _outOfStock;

  OutOfStockBloc(outOfStock)
      : _outOfStock = outOfStock,
        super(OutOfStockInitial()) {
    on<OutOfStockInit>((event, emit) async {
      try {
        emit(OutOfStockLoad());
        final stocks = await _outOfStock(50);
        emit(OutOfStockDisplay(stocks));
      } on CustomException catch (e) {
        emit(OutOfStockExceptionCatch(e.message));
      }
    });
  }
}
