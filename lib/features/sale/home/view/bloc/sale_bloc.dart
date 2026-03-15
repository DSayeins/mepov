import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/cart_data.dart';
import 'package:mepov/features/sale/home/controller/sale_controller.dart';

part 'sale_event.dart';
part 'sale_state.dart';

// ─────────────────────────────────────────────
//  SALE BLOC
//  Gestion des ventes et remboursements
// ─────────────────────────────────────────────

class SaleBloc extends Bloc<SaleEvent, SaleState> {
  final SaleController _controller;

  // Cache local
  List<CartData> _carts = [];
  int _totalAmount = 0;
  int _totalDiscount = 0;

  SaleBloc(this._controller) : super(const SaleInitial()) {
    on<SaleCalculate>(_onCalculate);
    on<SaleCashSale>(_onCashSale);
    on<SaleCreditSale>(_onCreditSale);
    on<SaleRefund>(_onRefund);
    on<SaleReset>(_onReset);
  }

  // ───────────────────────────────────────────
  //  CALCUL DU PANIER
  // ───────────────────────────────────────────

  Future<void> _onCalculate(SaleCalculate event, Emitter<SaleState> emit) async {
    try {
      emit(const SaleCalculating());

      _carts = event.carts;
      _totalAmount = _carts.fold<int>(0, (sum, cart) => sum + cart.totalPrice);
      _totalDiscount = _carts.fold<int>(0, (sum, cart) => sum + cart.discount);

      final net = _totalAmount; // totalPrice = price*qty - discount déjà net

      emit(SaleCalculated(
        totalAmount: _totalAmount,
        discount: _totalDiscount,
        net: net,
      ));
    } catch (e) {
      emit(SaleError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  VENTE AU COMPTANT
  // ───────────────────────────────────────────

  Future<void> _onCashSale(SaleCashSale event, Emitter<SaleState> emit) async {
    try {
      emit(const SaleProcessing());

      final saleData = SaleData(
        amount: _totalAmount,
        net: event.net,
        discount: _totalDiscount,
        transactionType: event.transactionType,
        paymentMethod: event.paymentMethod,
      );

      await _controller.storeCashSale(_carts, saleData);

      emit(const SaleCompleted());
    } catch (e) {
      emit(SaleError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  VENTE À CRÉDIT
  // ───────────────────────────────────────────

  Future<void> _onCreditSale(SaleCreditSale event, Emitter<SaleState> emit) async {
    try {
      emit(const SaleProcessing());

      final creditData = CreditSaleData(
        brut: _totalAmount,
        net: event.net,
        discount: _totalDiscount,
        customerId: event.customerId,
        transactionType: event.transactionType,
      );

      await _controller.storeCreditSale(_carts, creditData);

      emit(const SaleCompleted());
    } catch (e) {
      emit(SaleError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  REMBOURSEMENT
  // ───────────────────────────────────────────

  Future<void> _onRefund(SaleRefund event, Emitter<SaleState> emit) async {
    try {
      emit(const SaleProcessing());

      final refundData = RefundData(
        brut: _totalAmount,
        net: event.net,
        discount: _totalDiscount,
        description: event.description,
      );

      await _controller.storeRefund(_carts, refundData);

      emit(const SaleCompleted());
    } catch (e) {
      emit(SaleError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  RÉINITIALISATION
  // ───────────────────────────────────────────

  Future<void> _onReset(SaleReset event, Emitter<SaleState> emit) async {
    _carts = [];
    _totalAmount = 0;
    _totalDiscount = 0;
    emit(const SaleInitial());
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

  /// Helper : retourne le panier actuel
  List<CartData> get carts => _carts;

  /// Helper : retourne le montant total
  int get totalAmount => _totalAmount;

  /// Helper : retourne la remise totale
  int get totalDiscount => _totalDiscount;

  /// Helper : retourne le net à payer
  int get netAmount => _totalAmount;

  /// Helper : vérifie si le panier n'est pas vide
  bool get hasItems => _carts.isNotEmpty;

  /// Helper : retourne le nombre d'articles
  int get itemsCount => _carts.length;
}
