part of 'best_seller_bloc.dart';

@immutable
sealed class BestSellerState {}

final class BestSellerInitial extends BestSellerState {}

final class BestSellerDisplay extends BestSellerState {
  final List<BestSeller> bestSellers;

  BestSellerDisplay(this.bestSellers);
}

final class BestSellerLoad extends BestSellerState {}

final class BestSellerCatchException extends BestSellerState {
  final String message;

  BestSellerCatchException(this.message);
}
