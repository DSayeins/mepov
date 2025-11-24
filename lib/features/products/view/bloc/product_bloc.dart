import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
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
    on<ProductInit>(_onGetList);
    on<ProductUpdate>(_onUpdate);
    on<ProductStore>(_onStore);
    on<ProductDelete>(_onDelete);
    on<ProductSearch>(_onProductSearching);
    on<ProductExportExcel>(_onExportExcel);
  }

  Future<void> _onGetList(ProductInit event, Emitter emit) async {
    try {
      emit(ProductLoad());
      products = await _controller.getAll();
      _search(value: query);
      emit(ProductProvideData(products: products));
    } on CustomException catch (e) {
      emit(ProductFail(message: e.message));
    }
  }

  Future<void> _onUpdate(ProductUpdate event, Emitter emit) async {
    try {
      emit(ProductProcess());
      await _controller.update(event.product);
      emit(ProductSuccess());
    } on CustomException catch (e) {
      emit(ProductFail(message: e.message));
    }
  }

  Future<void> _onStore(ProductStore event, Emitter emit) async {
    try {
      emit(ProductProcess());
      await _controller.store(Product.fromMap(event.data));
      emit(ProductSuccess());
    } on CustomException catch (e) {
      emit(ProductFail(message: e.message));
    }
  }

  Future<void> _onDelete(ProductDelete event, Emitter emit) async {
    try {
      emit(ProductLoad());
      await _controller.delete(event.id);
      emit(ProductDeleteSuccess());
    } on CustomException catch (e) {
      emit(ProductFail(message: e.message));
    }
  }

  Future<void> _onProductSearching(ProductSearch event, Emitter emit) async {
    query = event.value;
    search = products.where((product) => product.name.toLowerCase().contains(query.toLowerCase())).toList();

    emit(ProductProvideData(products: search));
  }

  Future<void> _search({String value = ''}) async {
    search = products.where((product) => product.name.toLowerCase().contains(value.toLowerCase())).toList();
  }

  Future<void> _onExportExcel(ProductExportExcel event, Emitter emit) async {
    try {
      emit(ProductProcess());
      await _controller.exportExcel(event.products);
      emit(ProductExportSuccess());
    } on CustomException catch (e) {
      emit(ProductFail(message: e.message));
    }
  }
}
