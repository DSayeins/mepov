part of 'dashboard_bloc.dart';

// ─────────────────────────────────────────────
//  DASHBOARD STATES
// ─────────────────────────────────────────────

sealed class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

/// État initial
final class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

/// Chargement en cours
final class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

/// Dashboard chargé avec toutes les données
final class DashboardLoaded extends DashboardState {
  const DashboardLoaded(this.stats);

  final DashboardStats stats;

  @override
  List<Object?> get props => [stats];
}

/// Erreur
final class DashboardError extends DashboardState {
  const DashboardError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
