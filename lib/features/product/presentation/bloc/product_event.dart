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
  const CreateProductRequested(this.dto);

  final ProductDto dto;

  @override
  List<Object> get props => [dto];
}

final class UpdateProductRequested extends ProductEvent {
  const UpdateProductRequested(this.dto);

  final ProductDto dto;

  @override
  List<Object> get props => [dto];
}

final class DeleteProductRequested extends ProductEvent {
  const DeleteProductRequested(this.id);

  final int id;

  @override
  List<Object> get props => [id];
}
