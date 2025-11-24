part of 'product_bloc.dart';

sealed class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

final class ProductInit extends ProductEvent {}

final class ProductUpdate extends ProductEvent {
  final Product product;

  const ProductUpdate({required this.product});
}

final class ProductStore extends ProductEvent {
  final Map<String, dynamic> data;

  const ProductStore({required this.data});
}

final class ProductDelete extends ProductEvent {
  final int id;

  const ProductDelete({required this.id});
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

final class ProductExportExcel extends ProductEvent {
  final List<Product> products;

  const ProductExportExcel(this.products);
}
