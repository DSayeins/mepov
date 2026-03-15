import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/credit_data.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/features/credit/controller/credit_controller.dart';

part 'credit_event.dart';
part 'credit_state.dart';

// ─────────────────────────────────────────────
//  CREDIT BLOC
//  Gestion des crédits et paiements
// ─────────────────────────────────────────────

class CreditBloc extends Bloc<CreditEvent, CreditState> {
  final CreditController _controller;

  // Cache local
  List<CreditData> _credits = [];

  CreditBloc(this._controller) : super(const CreditInitial()) {
    on<CreditInit>(_onInit);
    on<CreditLoadCredits>(_onLoadCredits);
    on<CreditSearch>(_onSearch);
    on<CreditLoadPayments>(_onLoadPayments);
    on<CreditAddPayment>(_onAddPayment);
    on<CreditExport>(_onExport);
    on<CreditExportPayments>(_onExportPayments);
    on<CreditRefresh>(_onRefresh);
  }

  // ───────────────────────────────────────────
  //  INITIALISATION & CHARGEMENT
  // ───────────────────────────────────────────

  Future<void> _onInit(CreditInit event, Emitter<CreditState> emit) async {
    await _loadCredits(emit);
  }

  Future<void> _onLoadCredits(CreditLoadCredits event, Emitter<CreditState> emit) async {
    await _loadCredits(emit);
  }

  Future<void> _loadCredits(Emitter<CreditState> emit) async {
    try {
      emit(const CreditLoading());

      _credits = await _controller.getAllCredits();

      emit(CreditLoaded(credits: _credits));
    } catch (e) {
      emit(CreditError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  RECHERCHE
  // ───────────────────────────────────────────

  Future<void> _onSearch(CreditSearch event, Emitter<CreditState> emit) async {
    try {
      if (event.query.isEmpty) {
        emit(CreditLoaded(credits: _credits));
        return;
      }

      final results = await _controller.searchCredits(event.query);
      emit(CreditLoaded(credits: results));
    } catch (e) {
      emit(CreditError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  PAIEMENTS
  // ───────────────────────────────────────────

  Future<void> _onLoadPayments(CreditLoadPayments event, Emitter<CreditState> emit) async {
    try {
      emit(const CreditPaymentsLoading());

      final credit = await _controller.getCreditById(event.creditId);
      if (credit == null) {
        emit(const CreditError('Crédit introuvable'));
        return;
      }

      final payments = await _controller.getPayments(event.creditId);

      emit(CreditPaymentsLoaded(credit: credit, payments: payments));
    } catch (e) {
      emit(CreditError(_extractMessage(e)));
    }
  }

  Future<void> _onAddPayment(CreditAddPayment event, Emitter<CreditState> emit) async {
    try {
      emit(const CreditProcessing());

      await _controller.addPayment(event.payment);

      // Recharger les crédits pour mettre à jour
      await _loadCredits(emit);

      emit(const CreditPaymentAdded());
    } catch (e) {
      emit(CreditError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  EXPORTS
  // ───────────────────────────────────────────

  Future<void> _onExport(CreditExport event, Emitter<CreditState> emit) async {
    try {
      emit(const CreditExporting());

      await _controller.exportCredits(event.credits);

      emit(const CreditExported());
    } catch (e) {
      emit(CreditError(_extractMessage(e)));
    }
  }

  Future<void> _onExportPayments(CreditExportPayments event, Emitter<CreditState> emit) async {
    try {
      emit(const CreditExporting());

      await _controller.exportCreditPayments(event.credit, event.payments);

      emit(const CreditExported());
    } catch (e) {
      emit(CreditError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  RAFRAÎCHISSEMENT
  // ───────────────────────────────────────────

  Future<void> _onRefresh(CreditRefresh event, Emitter<CreditState> emit) async {
    await _loadCredits(emit);
  }

  // ───────────────────────────────────────────
  //  HELPERS
  // ───────────────────────────────────────────

  String _extractMessage(dynamic exception) {
    if (exception is CustomException) {
      debugPrint(exception.message);
      return exception.message;
    }
    return 'Une erreur est survenue';
  }

  /// Helper : retourne tous les crédits
  List<CreditData> get credits => _credits;

  /// Helper : vérifie si des données sont chargées
  bool get hasData => _credits.isNotEmpty;

  /// Helper : retourne le total des crédits restants
  int get totalRemaining => _credits.fold(0, (sum, c) => sum + c.remain);
}
