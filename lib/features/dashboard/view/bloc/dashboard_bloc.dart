import 'package:bloc/bloc.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/features/dashboard/controller/dashboard_controller.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardController _controller;

  DashboardBloc(this._controller) : super(DashboardInitial()) {
    on<DashboardInit>(_onInit);
    on<DashboardInitOutofstock>(_onInitOutofstock);
    on<DashboardInitLastSale>(_onLastSale);
  }

  Future<void> _onInit(DashboardInit event, Emitter<DashboardState> emit) async {
    try {
      emit(DashboardLoadingCashier());
      final cashier = await _controller.getCashier();
      emit(DashboardProvideCashier(cashier));
    } on CustomException catch (e) {
      emit(DashboardFailure(e.message));
    }
  }

  Future<void> _onInitOutofstock(DashboardInitOutofstock event, Emitter<DashboardState> emit) async {
    try {
      emit(DashboardLoadingProducts());
      final products = await _controller.getOutofstock();
      emit(DashboardProvideProducts(products));
    } on CustomException catch (e) {
      emit(DashboardFailure(e.message));
    }
  }

  Future<void> _onLastSale(DashboardInitLastSale event, Emitter<DashboardState> emit) async {
    try {
      emit(DashboardLoadingLastSale());
      final sales = await _controller.getLastSale();
      emit(DashboardProvideLastSale(sales));
    } on CustomException catch (e) {
      emit(DashboardFailure(e.message));
    }
  }
}
