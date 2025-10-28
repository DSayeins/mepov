part of 'bring_back_bloc.dart';

@immutable
sealed class BringBackState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class BringBackInitial extends BringBackState {}

final class BringBackFetchList extends BringBackState {
  final List<BringBack> bringBacks;

  BringBackFetchList(this.bringBacks);
}

final class BringBackCatchException extends BringBackState {
  final String message;

  BringBackCatchException(this.message);
}

final class BringBackLoad extends BringBackState {}

final class BringBackInitFinished extends BringBackState {
  final List<Product> products;
  final CashRegister register;

  BringBackInitFinished(this.products, this.register);
}

final class BringBackSearchState extends BringBackState {
  final List<BringBack> bringBacks;

  BringBackSearchState(this.bringBacks);

  @override
  List<Object?> get props => [bringBacks];
}
