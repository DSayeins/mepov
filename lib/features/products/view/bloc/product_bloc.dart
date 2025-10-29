import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/products/controller/product_controller.dart';
part 'product_event.dart';
part 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductController _controller;

  List<Product> search = [];
  List<Product> products = [];
  String query = '';

  ProductBloc(this._controller) : super(ProductInitial()) {
    on<ProductFetchAllEvent>(_onProductFetchAll);
    on<ProductEditing>(_onProductEditing);
    on<ProductAdding>(_onProductAdding);
    on<ProductDeleting>(_onProductDeleting);
    on<ProductSearch>(_onProductSearching);
  }

  Future<void> _onProductFetchAll(
      ProductFetchAllEvent event, Emitter emit) async {
    try {
      emit(ProductListLoaded());
      products = await _controller.getAll();
      _search(value: query);
      emit(ProductDisplayList(products: products));
    } on CustomException catch (e) {
      emit(ProductError(message: e.message));
    }
  }

  Future<void> _onProductEditing(ProductEditing event, Emitter emit) async {
    try {
      await _controller.update(event.product);
      emit(ProductSuccess(message: AppText.successfullUpdated));
      products = await _controller.getAll();
      _search(value: query);
      emit(ProductDisplayList(products: search));
    } on CustomException catch (e) {
      emit(ProductError(message: e.message));
    }
  }

  Future<void> _onProductAdding(ProductAdding event, Emitter emit) async {
    try {
      await _controller.store(event.product);
      emit(ProductSuccess(message: AppText.successfullAdded));
      products = await _controller.getAll();
      _search(value: query);
      emit(ProductDisplayList(products: search));
    } on CustomException catch (e) {
      emit(ProductError(message: e.message));
    }
  }

  Future<void> _onProductDeleting(ProductDeleting event, Emitter emit) async {
    try {
      await _controller.delete(event.id);
      emit(ProductSuccess(message: AppText.successfullDeleted));
      products = await _controller.getAll();
      _search(value: query);
      emit(ProductDisplayList(products: search));
    } on CustomException catch (e) {
      emit(ProductError(message: e.message));
    }
  }

  Future<void> _onProductSearching(ProductSearch event, Emitter emit) async {
    query = event.value;
    search = products
        .where((product) =>
            product.name.toLowerCase().contains(query.toLowerCase()))
        .toList();

    emit(ProductDisplayList(products: search));
  }

  Future<void> _search({String value = ''}) async {
    search = products
        .where((product) =>
            product.name.toLowerCase().contains(value.toLowerCase()))
        .toList();
  }
}
