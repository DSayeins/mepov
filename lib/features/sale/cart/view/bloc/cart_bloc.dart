import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/cart_data.dart';

part 'cart_event.dart';
part 'cart_state.dart';

// ─────────────────────────────────────────────
//  CART BLOC
// ─────────────────────────────────────────────

class CartBloc extends Bloc<CartEvent, CartState> {
  List<CartData> _carts = [];

  CartBloc() : super(const CartInitial()) {
    on<CartAdd>(_onAdd);
    on<CartEmpty>(_onEmpty);
    on<CartUpdate>(_onUpdate);
    on<CartDelete>(_onDelete);
    on<CartReset>(_onReset);
  }

  // ─────────────────────────────────────────────
  //  AJOUT
  // ─────────────────────────────────────────────

  Future<void> _onAdd(CartAdd event, Emitter<CartState> emit) async {
    emit(const CartProcessing());

    final existingIndex = _carts.indexWhere((c) => c.productId == event.cart.productId);

    if (existingIndex != -1) {
      // ── Produit déjà dans le panier → on incrémente la quantité ──
      final existing = _carts[existingIndex];
      final newQuantity = existing.quantity + event.cart.quantity;

      // Vérification stock avec la quantité cumulée
      if (newQuantity > event.stockQuantity) {
        emit(CartError('Stock insuffisant — quantité disponible : ${event.stockQuantity}'));
        return;
      }

      // totalPrice est un getter — seule quantity suffit
      _carts[existingIndex] = existing.copyWith(quantity: newQuantity);
    } else {
      // ── Nouveau produit → vérification stock + ajout ──
      if (event.cart.quantity > event.stockQuantity) {
        emit(CartError('Stock insuffisant — quantité disponible : ${event.stockQuantity}'));
        return;
      }

      _carts.add(event.cart);
    }

    emit(CartUpdated(carts: List.unmodifiable(_carts)));
  }

  // ─────────────────────────────────────────────
  //  VIDER
  // ─────────────────────────────────────────────

  Future<void> _onEmpty(CartEmpty event, Emitter<CartState> emit) async {
    emit(const CartProcessing());
    _carts = [];
    emit(const CartEmptied());
  }

  // ─────────────────────────────────────────────
  //  MISE À JOUR
  // ─────────────────────────────────────────────

  Future<void> _onUpdate(CartUpdate event, Emitter<CartState> emit) async {
    emit(const CartProcessing());

    _carts = _carts.map((cart) {
      return cart.productId == event.cart.productId ? event.cart : cart;
    }).toList();

    emit(CartUpdated(carts: List.unmodifiable(_carts)));
  }

  // ─────────────────────────────────────────────
  //  SUPPRESSION
  // ─────────────────────────────────────────────

  Future<void> _onDelete(CartDelete event, Emitter<CartState> emit) async {
    emit(const CartProcessing());

    _carts = _carts.where((cart) => cart.productId != event.cart.productId).toList();

    emit(CartUpdated(carts: List.unmodifiable(_carts)));
  }

  // ─────────────────────────────────────────────
  //  RÉINITIALISATION
  // ─────────────────────────────────────────────

  Future<void> _onReset(CartReset event, Emitter<CartState> emit) async {
    _carts = [];
    emit(const CartInitial());
  }

  // ─────────────────────────────────────────────
  //  HELPERS
  // ─────────────────────────────────────────────

  List<CartData> get carts => List.unmodifiable(_carts);
  bool get hasItems => _carts.isNotEmpty;
  int get itemsCount => _carts.length;
  int get totalAmount => _carts.fold(0, (s, c) => s + c.totalPrice);
  int get totalDiscount => _carts.fold(0, (s, c) => s + c.discount);

  CartData? getItemById(int productId) => _carts.where((c) => c.productId == productId).firstOrNull;
}
