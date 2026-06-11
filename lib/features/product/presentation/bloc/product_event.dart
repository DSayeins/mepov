part of 'product_bloc.dart';

sealed class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object> get props => [];
}

final class LoadProductsRequested extends ProductEvent {
  const LoadProductsRequested();
}

final class CreateProductRequested extends ProductEvent {
  const CreateProductRequested(this.product);

  final Product product;

  @override
  List<Object> get props => [product];
}

final class UpdateProductRequested extends ProductEvent {
  const UpdateProductRequested(this.product);

  final Product product;

  @override
  List<Object> get props => [product];
}

final class DeleteProductRequested extends ProductEvent {
  const DeleteProductRequested(this.id);

  final String id;

  @override
  List<Object> get props => [id];
}

final class ExportProductsRequested extends ProductEvent {
  const ExportProductsRequested(this.products);

  final List<Product> products;

  @override
  List<Object> get props => [products];
}
