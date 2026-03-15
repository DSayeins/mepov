import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/sale/product/controller/sale_product_controller.dart';

part 'sale_product_event.dart';
part 'sale_product_state.dart';

// ─────────────────────────────────────────────
//  SALE PRODUCT BLOC
//  Gestion des produits pour la vente
// ─────────────────────────────────────────────

class SaleProductBloc extends Bloc<SaleProductEvent, SaleProductState> {
  final SaleProductController _controller;

  // Cache local
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  int? _categoryFilter;

  SaleProductBloc(this._controller) : super(const SaleProductInitial()) {
    on<SaleProductInit>(_onInit);
    on<SaleProductLoad>(_onLoad);
    on<SaleProductSearch>(_onSearch);
    on<SaleProductFilterAvailable>(_onFilterAvailable);
    on<SaleProductRefresh>(_onRefresh);
    on<SaleProductScanBarcode>(_onScanBarcode);
    on<SaleProductFilterByCategory>(_onFilterByCategory);
  }

  // ───────────────────────────────────────────
  //  INITIALISATION & CHARGEMENT
  // ───────────────────────────────────────────

  Future<void> _onInit(SaleProductInit event, Emitter<SaleProductState> emit) async {
    await _loadData(emit);
  }

  Future<void> _onLoad(SaleProductLoad event, Emitter<SaleProductState> emit) async {
    await _loadData(emit);
  }

  Future<void> _loadData(Emitter<SaleProductState> emit) async {
    try {
      emit(const SaleProductLoading());

      _products = await _controller.getAll();
      _filteredProducts = _products;
      _categoryFilter = null;

      emit(SaleProductLoaded(products: _filteredProducts));
    } catch (e) {
      emit(SaleProductError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  RECHERCHE
  // ───────────────────────────────────────────

  Future<void> _onSearch(SaleProductSearch event, Emitter<SaleProductState> emit) async {
    try {
      emit(const SaleProductLoading());

      if (event.query.isEmpty) {
        _filteredProducts = _products;
      } else {
        _filteredProducts = await _controller.search(event.query);
      }

      emit(SaleProductLoaded(products: _filteredProducts));
    } catch (e) {
      emit(SaleProductError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  FILTRE PAR DISPONIBILITÉ
  // ───────────────────────────────────────────

  Future<void> _onFilterAvailable(SaleProductFilterAvailable event, Emitter<SaleProductState> emit) async {
    try {
      emit(const SaleProductLoading());

      _filteredProducts = event.availableOnly
          ? _products.where((p) => p.quantity > 0).toList()
          : _products;

      emit(SaleProductLoaded(products: _filteredProducts));
    } catch (e) {
      emit(SaleProductError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  RAFRAÎCHISSEMENT
  // ───────────────────────────────────────────

  Future<void> _onRefresh(SaleProductRefresh event, Emitter<SaleProductState> emit) async {
    await _loadData(emit);
  }

  // ───────────────────────────────────────────
  //  FILTRE PAR CATÉGORIE
  // ───────────────────────────────────────────

  Future<void> _onFilterByCategory(SaleProductFilterByCategory event, Emitter<SaleProductState> emit) async {
    _categoryFilter = event.categoryId;
    var filtered = _products;
    if (_categoryFilter != null) {
      filtered = filtered.where((p) => p.categoryId == _categoryFilter).toList();
    }
    _filteredProducts = filtered;
    emit(SaleProductLoaded(products: _filteredProducts));
  }

  // ───────────────────────────────────────────
  //  HELPERS
  // ───────────────────────────────────────────

  String _extractMessage(dynamic exception) {
    if (exception is Exception) {
      return exception.toString().replaceFirst('Exception: ', '');
    }
    return 'Une erreur est survenue';
  }

  /// Helper : retourne tous les produits
  List<Product> get products => _filteredProducts;

  /// Helper : retourne tous les produits (non filtrés)
  List<Product> get allProducts => _products;

  /// Helper : vérifie si des données sont chargées
  bool get hasData => _products.isNotEmpty;

  /// Helper : retourne le nombre de produits
  int get productsCount => _filteredProducts.length;

  /// Helper : retourne le nombre de produits disponibles
  int get availableCount => _products.where((p) => p.quantity > 0).length;

  /// Helper : retourne le nombre de produits en rupture
  int get outOfStockCount => _products.where((p) => p.quantity <= 0).length;

  // ───────────────────────────────────────────
  //  SCAN CODE-BARRES
  // ───────────────────────────────────────────

  Future<void> _onScanBarcode(SaleProductScanBarcode event, Emitter<SaleProductState> emit) async {
    final barcode = event.barcode.trim();
    if (barcode.isEmpty) return;

    try {
      final product = await _controller.getByBarcode(barcode);
      if (product != null) {
        emit(SaleProductBarcodeFound(product));
        // Restaure la liste courante après l'émission pour ne pas perdre l'affichage
        emit(SaleProductLoaded(products: _filteredProducts));
      } else {
        emit(SaleProductBarcodeNotFound(barcode));
        emit(SaleProductLoaded(products: _filteredProducts));
      }
    } catch (e) {
      emit(SaleProductBarcodeNotFound(barcode));
      emit(SaleProductLoaded(products: _filteredProducts));
    }
  }
}
