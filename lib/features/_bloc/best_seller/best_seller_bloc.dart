import 'package:bloc/bloc.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/best_seller.dart';
import 'package:mepov/features/dashboard/domain/usecases/get_best_sellers.dart';
import 'package:meta/meta.dart';

part 'best_seller_event.dart';
part 'best_seller_state.dart';

class BestSellerBloc extends Bloc<BestSellerEvent, BestSellerState> {
  final GetBestSellers _bestSellers;

  BestSellerBloc(bestSellers)
      : _bestSellers = bestSellers,
        super(BestSellerInitial()) {
    on<BestSellerInit>((event, emit) async {
      try {
        emit(BestSellerLoad());
        final list = await _bestSellers();
        emit(BestSellerDisplay(list));
      } on CustomException catch (e) {
        emit(BestSellerCatchException(e.message));
      }
    });
  }
}
