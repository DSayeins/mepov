import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/transaction_history.dart';
import 'package:mepov/features/payment/controller/payment_controller.dart';

part 'payment_event.dart';
part 'payment_state.dart';

// ─────────────────────────────────────────────
//  PAYMENT BLOC
//  Gestion des paiements
// ─────────────────────────────────────────────

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final PaymentController _controller;

  // Cache local
  List<Payment> _payments = [];
  TransactionHistory? _transaction;

  PaymentBloc(this._controller) : super(const PaymentInitial()) {
    on<PaymentInit>(_onInit);
    on<PaymentCalculate>(_onCalculate);
    on<PaymentAdd>(_onAdd);
    on<PaymentRemove>(_onRemove);
    on<PaymentValidate>(_onValidate);
  }

  // ───────────────────────────────────────────
  //  INITIALISATION & CHARGEMENT
  // ───────────────────────────────────────────

  Future<void> _onInit(PaymentInit event, Emitter<PaymentState> emit) async {
    try {
      emit(const PaymentLoading());

      _payments = await _controller.getBySale(event.saleId);
      _transaction = await _controller.getTransaction(event.saleId);

      if (_transaction == null) {
        emit(const PaymentError('Transaction introuvable'));
        return;
      }

      emit(PaymentLoaded(payments: _payments, transaction: _transaction!));
    } catch (e) {
      emit(PaymentError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  CALCUL DES PAIEMENTS
  // ───────────────────────────────────────────

  Future<void> _onCalculate(PaymentCalculate event, Emitter<PaymentState> emit) async {
    try {
      emit(const PaymentProcessing());

      final paid = event.payments.fold<int>(0, (sum, p) => sum + p.amount);
      final remain = event.total - paid;

      emit(PaymentCalculUpdated(paid: paid, remain: remain));
    } catch (e) {
      emit(PaymentError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  AJOUT DE PAIEMENT
  // ───────────────────────────────────────────

  Future<void> _onAdd(PaymentAdd event, Emitter<PaymentState> emit) async {
    try {
      emit(const PaymentProcessing());

      await _controller.add(event.payment);

      // Recharger les données
      if (_transaction != null) {
        await _onInit(PaymentInit(_transaction!.id), emit);
      }

      emit(const PaymentAdded());
    } catch (e) {
      emit(PaymentError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  SUPPRESSION DE PAIEMENT
  // ───────────────────────────────────────────

  Future<void> _onRemove(PaymentRemove event, Emitter<PaymentState> emit) async {
    try {
      emit(const PaymentProcessing());

      await _controller.remove(event.payment);

      // Recharger les données
      if (_transaction != null) {
        await _onInit(PaymentInit(_transaction!.id), emit);
      }

      emit(const PaymentRemoved());
    } catch (e) {
      emit(PaymentError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  VALIDATION DE TRANSACTION
  // ───────────────────────────────────────────

  Future<void> _onValidate(PaymentValidate event, Emitter<PaymentState> emit) async {
    try {
      emit(const PaymentProcessing());

      await _controller.validateTransaction(event.saleId);

      emit(const PaymentValidated());
    } catch (e) {
      emit(PaymentError(_extractMessage(e)));
    }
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

  /// Helper : retourne tous les paiements
  List<Payment> get payments => _payments;

  /// Helper : retourne la transaction
  TransactionHistory? get transaction => _transaction;

  /// Helper : vérifie si des données sont chargées
  bool get hasData => _transaction != null;

  /// Helper : retourne le nombre total de paiements
  int get paymentsCount => _payments.length;

  /// Helper : retourne le total payé
  int get totalPaid => _payments.fold<int>(0, (sum, p) => sum + p.amount);
}
