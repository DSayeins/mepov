import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/features/product/domain/models/product_sales_stat.dart';
import 'package:mepov/features/product/domain/models/product_stats.dart';
import 'package:mepov/features/product/domain/usecases/get_product_stats.dart';

part 'product_stats_event.dart';
part 'product_stats_state.dart';

class ProductStatsBloc extends Bloc<ProductStatsEvent, ProductStatsState> {
  ProductStatsBloc({required GetProductStats getProductStats})
    : _getProductStats = getProductStats,
      super(ProductStatsInitial()) {
    on<LoadProductStatsRequested>(_onLoad);
  }

  final GetProductStats _getProductStats;

  Future<void> _onLoad(LoadProductStatsRequested event, Emitter<ProductStatsState> emit) async {
    emit(ProductStatsLoading());
    final result = await _getProductStats(from: event.from, to: event.to, sort: event.sort);
    result.fold((failure) => emit(ProductStatsFailure(failure.message)), (stats) => emit(ProductStatsLoaded(stats)));
  }
}
