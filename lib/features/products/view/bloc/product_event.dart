part of 'product_bloc.dart';

sealed class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

final class ProductFetchAllEvent extends ProductEvent {}

final class ProductEditing extends ProductEvent {
  final Product product;

  const ProductEditing({required this.product});
}

final class ProductAdding extends ProductEvent {
  final Product product;

  const ProductAdding({required this.product});
}

final class ProductDeleting extends ProductEvent {
  final int id;

  const ProductDeleting({required this.id});
}

final class ProductSearching extends ProductEvent {
  final String query;

  const ProductSearching(this.query);
}

final class ProductDisplayError extends ProductEvent {}

final class ProductSearch extends ProductEvent {
  final String value;

  const ProductSearch(this.value);

  @override
  List<Object?> get props => [value];
}
