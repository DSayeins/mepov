import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/product/domain/usecases/create_product.dart';
import 'package:mepov/features/product/domain/usecases/delete_product.dart';
import 'package:mepov/features/product/domain/usecases/export_products.dart';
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
    required ExportProducts exportProducts,
    required ActivityLogService activityLogService,
  }) : _getAllProducts = getAllProducts,
       _createProduct = createProduct,
       _updateProduct = updateProduct,
       _deleteProduct = deleteProduct,
       _exportProducts = exportProducts,
       _activityLogService = activityLogService,
       super(ProductInitial()) {
    on<LoadProductsRequested>(_onLoad);
    on<CreateProductRequested>(_onCreate);
    on<UpdateProductRequested>(_onUpdate);
    on<DeleteProductRequested>(_onDelete);
    on<ExportProductsRequested>(_onExport);
  }

  final GetAllProducts _getAllProducts;
  final CreateProduct _createProduct;
  final UpdateProduct _updateProduct;
  final DeleteProduct _deleteProduct;
  final ExportProducts _exportProducts;
  final ActivityLogService _activityLogService;

  Future<void> _onLoad(LoadProductsRequested event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    final result = await _getAllProducts();
    result.fold((failure) => emit(ProductFailure(failure.message)), (products) => emit(ProductLoaded(products)));
  }

  Future<void> _onCreate(CreateProductRequested event, Emitter<ProductState> emit) async {
    emit(ProductProcessing());
    final result = await _createProduct(event.product);
    result.fold(
      (failure) => emit(ProductFailure(failure.message)),
      (_) {
        _activityLogService.log(ActivityAction.productCreated, details: event.product.name);
        add(const LoadProductsRequested());
      },
    );
  }

  Future<void> _onUpdate(UpdateProductRequested event, Emitter<ProductState> emit) async {
    emit(ProductProcessing());
    final result = await _updateProduct(event.product);
    result.fold(
      (failure) => emit(ProductFailure(failure.message)),
      (_) {
        _activityLogService.log(ActivityAction.productUpdated, details: event.product.name);
        add(const LoadProductsRequested());
      },
    );
  }

  Future<void> _onDelete(DeleteProductRequested event, Emitter<ProductState> emit) async {
    // Nom relevé avant la suppression, pour le journal.
    final current = state;
    final name = current is ProductLoaded ? current.products.where((p) => p.id == event.id).firstOrNull?.name : null;

    emit(ProductProcessing());
    final result = await _deleteProduct(event.id);
    result.fold(
      (failure) => emit(ProductFailure(failure.message)),
      (_) {
        _activityLogService.log(ActivityAction.productDeleted, details: name);
        add(const LoadProductsRequested());
      },
    );
  }

  Future<void> _onExport(ExportProductsRequested event, Emitter<ProductState> emit) async {
    emit(ProductExporting());
    final result = await _exportProducts(event.products);

    result.fold(
      (failure) => emit(ProductFailure(failure.message)),
      (path) => emit(ProductExported(path: path)),
    );
  }
}
