import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/dtos/product_dto.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/product/domain/usecases/create_product.dart';
import 'package:mepov/features/product/domain/usecases/delete_product.dart';
import 'package:mepov/features/product/domain/usecases/get_all_products.dart';
import 'package:mepov/features/product/domain/usecases/update_product.dart';

part 'product_event.dart';
part 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  ProductBloc({
    required GetAllProducts getAllProducts,
    required CreateProduct createProduct,
    required UpdateProduct updateProduct,
    required DeleteProduct deleteProduct,
  })  : _getAllProducts = getAllProducts,
        _createProduct = createProduct,
        _updateProduct = updateProduct,
        _deleteProduct = deleteProduct,
        super(ProductInitial()) {
    on<LoadProductsRequested>(_onLoad);
    on<CreateProductRequested>(_onCreate);
    on<UpdateProductRequested>(_onUpdate);
    on<DeleteProductRequested>(_onDelete);
  }

  final GetAllProducts _getAllProducts;
  final CreateProduct _createProduct;
  final UpdateProduct _updateProduct;
  final DeleteProduct _deleteProduct;

  Future<void> _onLoad(LoadProductsRequested event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    final result = await _getAllProducts();
    result.fold(
      (failure) => emit(ProductFailure(failure.message)),
      (products) => emit(ProductLoaded(products)),
    );
  }

  Future<void> _onCreate(CreateProductRequested event, Emitter<ProductState> emit) async {
    emit(ProductProcessing());
    final result = await _createProduct(event.dto);
    result.fold(
      (failure) => emit(ProductFailure(failure.message)),
      (_) => add(const LoadProductsRequested()),
    );
  }

  Future<void> _onUpdate(UpdateProductRequested event, Emitter<ProductState> emit) async {
    emit(ProductProcessing());
    final result = await _updateProduct(event.dto);
    result.fold(
      (failure) => emit(ProductFailure(failure.message)),
      (_) => add(const LoadProductsRequested()),
    );
  }

  Future<void> _onDelete(DeleteProductRequested event, Emitter<ProductState> emit) async {
    emit(ProductProcessing());
    final result = await _deleteProduct(event.id);
    result.fold(
      (failure) => emit(ProductFailure(failure.message)),
      (_) => add(const LoadProductsRequested()),
    );
  }
}
