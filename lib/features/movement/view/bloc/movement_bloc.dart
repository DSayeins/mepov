import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/movement/controller/movement_controller.dart';

part 'movement_event.dart';
part 'movement_state.dart';

// ─────────────────────────────────────────────
//  MOVEMENT BLOC
//  Gestion des mouvements de stock
// ─────────────────────────────────────────────

class MovementBloc extends Bloc<MovementEvent, MovementState> {
  final MovementController _controller;

  // Cache local
  List<Movement> _movements = [];
  Product? _product;

  MovementBloc(this._controller) : super(const MovementInitial()) {
    on<MovementInit>(_onInit);
    on<MovementLoad>(_onLoad);
    on<MovementCreate>(_onCreate);
    on<MovementDelete>(_onDelete);
    on<MovementExport>(_onExport);
    on<MovementRefresh>(_onRefresh);
  }

  // ───────────────────────────────────────────
  //  INITIALISATION & CHARGEMENT
  // ───────────────────────────────────────────

  Future<void> _onInit(MovementInit event, Emitter<MovementState> emit) async {
    await _loadData(event.productId, emit);
  }

  Future<void> _onLoad(MovementLoad event, Emitter<MovementState> emit) async {
    await _loadData(event.productId, emit);
  }

  Future<void> _loadData(int productId, Emitter<MovementState> emit) async {
    try {
      emit(const MovementLoading());

      _movements = await _controller.getByProduct(productId);
      _product = await _controller.getProduct(productId);

      if (_product == null) {
        emit(const MovementError('Produit introuvable'));
        return;
      }

      emit(MovementLoaded(movements: _movements, product: _product!));
    } catch (e) {
      emit(MovementError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  CRÉATION DE MOUVEMENT
  // ───────────────────────────────────────────

  Future<void> _onCreate(MovementCreate event, Emitter<MovementState> emit) async {
    try {
      emit(const MovementProcessing());

      await _controller.add(event.movement);

      if (_product != null) {
        // Recharger les données
        await _loadData(_product!.id, emit);
      }

      emit(const MovementCreated());
    } catch (e) {
      emit(MovementError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  SUPPRESSION DE MOUVEMENT
  // ───────────────────────────────────────────

  Future<void> _onDelete(MovementDelete event, Emitter<MovementState> emit) async {
    try {
      emit(const MovementProcessing());

      await _controller.delete(event.id);

      // Recharger les données
      if (_product != null) {
        await _loadData(_product!.id, emit);
      }

      emit(const MovementDeleted());
    } catch (e) {
      emit(MovementError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  EXPORT EXCEL
  // ───────────────────────────────────────────

  Future<void> _onExport(MovementExport event, Emitter<MovementState> emit) async {
    try {
      emit(const MovementExporting());

      await _controller.exportExcel(product: event.product, movements: event.movements);

      emit(const MovementExported());
    } catch (e) {
      emit(MovementError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  RAFRAÎCHISSEMENT
  // ───────────────────────────────────────────

  Future<void> _onRefresh(MovementRefresh event, Emitter<MovementState> emit) async {
    await _loadData(event.productId, emit);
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

  /// Helper : retourne tous les mouvements
  List<Movement> get movements => _movements;

  /// Helper : retourne le produit
  Product? get product => _product;

  /// Helper : vérifie si des données sont chargées
  bool get hasData => _product != null && _movements.isNotEmpty;

  /// Helper : retourne le nombre total de mouvements
  int get movementsCount => _movements.length;
}
