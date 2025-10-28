part of 'bring_back_add_bloc.dart';

@immutable
sealed class BringBackAddState {}

final class BringBackAddInitial extends BringBackAddState {}

final class BringBackAddLoaad extends BringBackAddState {}

final class BringBackAddInitFinished extends BringBackAddState {
  final List<Product> products;
  final CashRegister register;

  BringBackAddInitFinished(this.products, this.register);
}
