import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/products/domain/usecases/product_delete.dart';
import 'package:mepov/features/products/domain/usecases/product_get_all.dart';
import 'package:mepov/features/products/domain/usecases/product_store.dart';
import 'package:mepov/features/products/domain/usecases/product_update.dart';

part 'product_event.dart';
part 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductGetAll _getAll;
  final ProductUpdate _update;
  final ProductStore _store;
  final ProductDelete _delete;

  List<Product> search = [];
  List<Product> products = [];
  String query = '';

  ProductBloc(
    this._getAll,
    this._update,
    this._store,
    this._delete,
  ) : super(ProductInitial()) {
    on<ProductFetchAllEvent>(_onProductFetchAll);
    on<ProductEditing>(_onProductEditing);
    on<ProductAdding>(_onProductAdding);
    on<ProductDeleting>(_onProductDeleting);
    on<ProductSearch>(_onProductSearching);
  }

  Future<void> _onProductFetchAll(ProductFetchAllEvent event, Emitter emit) async {
    try {
      emit(ProductListLoaded());
      products = await _getAll();
      _search(value: query);
      emit(ProductDisplayList(products: products));
    } on CustomException catch (e) {
      emit(ProductError(message: e.message));
    }
  }

  Future<void> _onProductEditing(ProductEditing event, Emitter emit) async {
    try {
      await _update(event.product);
      emit(ProductSuccess(message: AppText.successfullUpdated));
      products = await _getAll();
      _search(value: query);
      emit(ProductDisplayList(products: search));
    } on CustomException catch (e) {
      emit(ProductError(message: e.message));
    }
  }

  Future<void> _onProductAdding(ProductAdding event, Emitter emit) async {
    try {
      await _store(event.product);
      emit(ProductSuccess(message: AppText.successfullAdded));
      products = await _getAll();
      _search(value: query);
      emit(ProductDisplayList(products: search));
    } on CustomException catch (e) {
      emit(ProductError(message: e.message));
    }
  }

  Future<void> _onProductDeleting(ProductDeleting event, Emitter emit) async {
    try {
      await _delete(event.id);
      emit(ProductSuccess(message: AppText.successfullDeleted));
      products = await _getAll();
      _search(value: query);
      emit(ProductDisplayList(products: search));
    } on CustomException catch (e) {
      emit(ProductError(message: e.message));
    }
  }

  Future<void> _onProductSearching(ProductSearch event, Emitter emit) async {
    query = event.value;
    search = products.where((product) => product.name.toLowerCase().contains(query.toLowerCase())).toList();

    emit(ProductDisplayList(products: search));
  }

  Future<void> _search({String value = ''}) async {
    search = products.where((product) => product.name.toLowerCase().contains(value.toLowerCase())).toList();
  }
}
