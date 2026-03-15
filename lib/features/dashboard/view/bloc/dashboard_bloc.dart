import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/dashboard_stats.dart';
import 'package:mepov/features/dashboard/controller/dashboard_controller.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

// ─────────────────────────────────────────────
//  DASHBOARD BLOC
// ─────────────────────────────────────────────

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardController _controller;

  DashboardBloc(this._controller) : super(const DashboardInitial()) {
    on<DashboardInit>(_onInit);
    on<DashboardRefresh>(_onRefresh);
  }

  // ───────────────────────────────────────────
  //  INITIALISATION
  // ───────────────────────────────────────────

  Future<void> _onInit(DashboardInit event, Emitter<DashboardState> emit) async {
    await _load(emit);
  }

  // ───────────────────────────────────────────
  //  RAFRAÎCHISSEMENT
  // ───────────────────────────────────────────

  Future<void> _onRefresh(DashboardRefresh event, Emitter<DashboardState> emit) async {
    // ✅ Appel direct à _load — pas de add() dans un handler
    await _load(emit);
  }

  // ───────────────────────────────────────────
  //  CHARGEMENT COMMUN
  // ───────────────────────────────────────────

  Future<void> _load(Emitter<DashboardState> emit) async {
    try {
      emit(const DashboardLoading());
      // ✅ getStats() fait déjà tout en parallèle en interne —
      //    inutile de refaire un Future.wait ici
      final stats = await _controller.getStats();
      emit(DashboardLoaded(stats));
    } catch (e) {
      emit(DashboardError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  HELPERS PRIVÉS
  // ───────────────────────────────────────────

  // ✅ Gère CustomException correctement
  String _extractMessage(dynamic e) {
    if (e is CustomException) {
      debugPrint(e.message);
      return e.message;
    }
    return 'Une erreur est survenue';
  }
}
