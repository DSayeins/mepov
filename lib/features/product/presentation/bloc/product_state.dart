part of 'product_bloc.dart';

sealed class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

final class ProductInitial extends ProductState {}

final class ProductLoading extends ProductState {}

final class ProductProcessing extends ProductState {}

final class ProductLoaded extends ProductState {
  const ProductLoaded(this.products);

  final List<Product> products;

  @override
  List<Object?> get props => [products];
}

final class ProductFailure extends ProductState {
  const ProductFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class ProductExporting extends ProductState {}

final class ProductExported extends ProductState {
  const ProductExported({this.path});

  final String? path;

  @override
  List<Object?> get props => [path];
}
