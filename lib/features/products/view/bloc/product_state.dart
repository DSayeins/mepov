part of 'product_bloc.dart';

sealed class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object> get props => [];
}

final class ProductInitial extends ProductState {}

final class ProductProvideData extends ProductState {
  final List<Product> products;

  const ProductProvideData({required this.products});

  @override
  List<Object> get props => [products];
}

final class ProductLoad extends ProductState {}

final class ProductFail extends ProductState {
  final String message;

  const ProductFail({required this.message});
}

final class ProductSuccess extends ProductState {}

final class ProductProcess extends ProductState {}

final class ProductDeleteSuccess extends ProductState {}

final class ProductExportSuccess extends ProductState {}
