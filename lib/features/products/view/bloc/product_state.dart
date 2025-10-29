part of 'product_bloc.dart';

sealed class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object> get props => [];
}

final class ProductInitial extends ProductState {}

final class ProductDisplayList extends ProductState {
  final List<Product> products;

  const ProductDisplayList({required this.products});

  @override
  List<Object> get props => [products];
}

final class ProductListLoaded extends ProductState {}

final class ProductError extends ProductState {
  final String message;

  const ProductError({required this.message});
}

final class ProductSuccess extends ProductState {
  final String message;

  const ProductSuccess({required this.message});
}
