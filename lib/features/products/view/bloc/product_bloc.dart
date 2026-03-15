import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/products/controller/product_controller.dart';

part 'product_event.dart';
part 'product_state.dart';

// ─────────────────────────────────────────────
//  PRODUCT BLOC
// ─────────────────────────────────────────────

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductController _controller;

  // Source de vérité locale — jamais exposée publiquement
  List<Product> _allProducts = [];
  String _searchQuery = '';
  int? _categoryFilter;

  ProductBloc(this._controller) : super(const ProductInitial()) {
    on<ProductInit>(_onInit);
    on<ProductSearch>(_onSearch);
    on<ProductCreate>(_onCreate);
    on<ProductUpdate>(_onUpdate);
    on<ProductDelete>(_onDelete);
    on<ProductExport>(_onExport);
    on<ProductRefresh>(_onRefresh);
    on<ProductFilterByCategory>(_onFilterByCategory);
  }

  // ───────────────────────────────────────────
  //  INITIALISATION & CHARGEMENT
  // ───────────────────────────────────────────

  Future<void> _onInit(ProductInit event, Emitter<ProductState> emit) async {
    await _loadProducts(emit);
  }

  Future<void> _onRefresh(ProductRefresh event, Emitter<ProductState> emit) async {
    await _loadProducts(emit, forceRefresh: true);
  }

  Future<void> _loadProducts(Emitter<ProductState> emit, {bool forceRefresh = false}) async {
    try {
      emit(const ProductLoading());
      _allProducts = await _controller.getAll(forceRefresh: forceRefresh);
      // Réinitialise la recherche et le filtre catégorie au chargement initial uniquement
      if (!forceRefresh) {
        _searchQuery = '';
        _categoryFilter = null;
      }
      _emitFiltered(emit);
    } catch (e) {
      emit(ProductError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  RECHERCHE
  // ───────────────────────────────────────────

  void _onSearch(ProductSearch event, Emitter<ProductState> emit) {
    _searchQuery = event.query.trim().toLowerCase();
    _emitFiltered(emit);
  }

  // ───────────────────────────────────────────
  //  FILTRE CATÉGORIE
  // ───────────────────────────────────────────

  void _onFilterByCategory(ProductFilterByCategory event, Emitter<ProductState> emit) {
    _categoryFilter = event.categoryId;
    _emitFiltered(emit);
  }

  // ───────────────────────────────────────────
  //  CRUD
  // ───────────────────────────────────────────

  Future<void> _onCreate(ProductCreate event, Emitter<ProductState> emit) async {
    try {
      emit(const ProductProcessing());
      await _controller.store(event.product);
      _allProducts = await _controller.getAll(forceRefresh: true);
      emit(const ProductCreated());
      // ✅ Ré-applique le filtre actif après rechargement
      _emitFiltered(emit);
    } catch (e) {
      emit(ProductError(_extractMessage(e)));
    }
  }

  Future<void> _onUpdate(ProductUpdate event, Emitter<ProductState> emit) async {
    try {
      emit(const ProductProcessing());
      await _controller.update(event.product);
      _allProducts = await _controller.getAll(forceRefresh: true);
      emit(const ProductUpdated());
      _emitFiltered(emit);
    } catch (e) {
      emit(ProductError(_extractMessage(e)));
    }
  }

  Future<void> _onDelete(ProductDelete event, Emitter<ProductState> emit) async {
    try {
      emit(const ProductProcessing());
      await _controller.delete(event.id);
      _allProducts = await _controller.getAll(forceRefresh: true);
      emit(const ProductDeleted());
      _emitFiltered(emit);
    } catch (e) {
      emit(ProductError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  EXPORT
  // ───────────────────────────────────────────

  Future<void> _onExport(ProductExport event, Emitter<ProductState> emit) async {
    try {
      emit(const ProductExporting());
      await _controller.exportProducts(event.products);
      emit(const ProductExported());
      // ✅ Restaure le state liste — le builder ne reste pas sur ProductExported
      _emitFiltered(emit);
    } catch (e) {
      emit(ProductError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  HELPERS PRIVÉS
  // ───────────────────────────────────────────

  /// Émet [ProductLoaded] en appliquant les filtres actifs (recherche + catégorie).
  void _emitFiltered(Emitter<ProductState> emit) {
    var filtered = _allProducts;
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((p) => p.name.toLowerCase().contains(_searchQuery)).toList();
    }
    if (_categoryFilter != null) {
      filtered = filtered.where((p) => p.categoryId == _categoryFilter).toList();
    }
    // ✅ List.unmodifiable — le state ne doit pas être muté par le screen
    emit(ProductLoaded(products: List.unmodifiable(filtered)));
  }

  String _extractMessage(dynamic exception) {
    debugPrint('ProductBloc exception: $exception');
    if (exception is CustomException) return exception.message;
    return 'Une erreur est survenue';
  }
}
