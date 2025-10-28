import 'package:bloc/bloc.dart';
import 'package:mepov/cores/models/cash_register.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/cash_register/domain/usecases/cash_register_get_last.dart';
import 'package:mepov/features/products/domain/usecases/product_get_all.dart';
import 'package:meta/meta.dart';

part 'bring_back_add_event.dart';
part 'bring_back_add_state.dart';

class BringBackAddBloc extends Bloc<BringBackAddEvent, BringBackAddState> {
  final ProductGetAll _productGetAll;
  final CashRegisterGetLast _registerGetLast;

  BringBackAddBloc({productGetAll, registerGetLast})
      : _productGetAll = productGetAll,
        _registerGetLast = registerGetLast,
        super(BringBackAddInitial()) {
    on<BringBackAddInit>((event, emit) async {
      emit(BringBackAddLoaad());
      final products = await _productGetAll();
      final register = await _registerGetLast();
      emit(BringBackAddInitFinished(products, register!));
    });
  }
}
