import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/sale_product.dart';
import 'package:mepov/features/sale/product/controller/sale_product_controller.dart';

part 'sale_product_event.dart';
part 'sale_product_state.dart';

class SaleProductBloc extends Bloc<SaleProductEvent, SaleProductState> {
  final SaleProductController _controller;

  List<SaleProduct> products = [];

  SaleProductBloc(this._controller) : super(SaleProductInitial()) {
    on<SaleProductInit>(_onInit);
    on<SaleProductSearch>(_onSearch);
  }

  Future<void> _onInit(SaleProductInit event, Emitter emit) async {
    try {
      emit(SaleProductLoad());
      products = await _controller.getAll();
      emit(SaleProductProvideData(products));
    } on CustomException catch (e) {
      emit(SaleProductFail(e.message));
    }
  }

  Future<void> _onSearch(SaleProductSearch event, Emitter emit) async {
    try {
      emit(SaleProductProcess());

      final value = event.value;
      final result = products
          .where((product) =>
              product.name.toLowerCase().contains(value.toLowerCase()))
          .toList();

      emit(SaleProductProvideData(result));
    } on CustomException catch (e) {
      emit(SaleProductFail(e.message));
    }
  }
}
