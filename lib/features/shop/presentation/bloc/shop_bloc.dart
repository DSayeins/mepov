import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/features/shop/domain/usecases/get_all_shops.dart';
import 'package:mepov/features/shop/domain/usecases/select_shop.dart';

part 'shop_event.dart';
part 'shop_state.dart';

class ShopBloc extends Bloc<ShopEvent, ShopState> {
  ShopBloc({required GetAllShops getAllShops, required SelectShop selectShop})
      : _getAllShops = getAllShops,
        _selectShop = selectShop,
        super(ShopInitial()) {
    on<LoadShopsRequested>(_onLoad);
    on<SelectShopRequested>(_onSelect);
  }

  final GetAllShops _getAllShops;
  final SelectShop _selectShop;

  Future<void> _onLoad(LoadShopsRequested event, Emitter<ShopState> emit) async {
    emit(ShopLoading());
    final result = await _getAllShops();
    result.fold(
      (failure) => emit(ShopFailure(failure.message)),
      (shops) => emit(ShopLoaded(shops)),
    );
  }

  Future<void> _onSelect(SelectShopRequested event, Emitter<ShopState> emit) async {
    final result = await _selectShop(event.shop);
    result.fold(
      (failure) => emit(ShopFailure(failure.message)),
      (_) => emit(ShopSelected(event.shop)),
    );
  }
}
