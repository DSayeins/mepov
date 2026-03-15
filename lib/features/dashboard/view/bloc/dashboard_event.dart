part of 'dashboard_bloc.dart';

// ─────────────────────────────────────────────
//  DASHBOARD EVENTS
// ─────────────────────────────────────────────

sealed class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

/// Initialisation complète du dashboard
final class DashboardInit extends DashboardEvent {
  const DashboardInit();
}

/// Chargement des KPIs (indicateurs de performance)
final class DashboardLoadKpis extends DashboardEvent {
  const DashboardLoadKpis();
}

/// Chargement des produits en rupture de stock
final class DashboardLoadOutOfStock extends DashboardEvent {
  const DashboardLoadOutOfStock();
}

/// Chargement des ventes récentes
final class DashboardLoadRecentSales extends DashboardEvent {
  const DashboardLoadRecentSales({this.limit});

  final int? limit;

  @override
  List<Object?> get props => [limit];
}

/// Rafraîchissement complet des données
final class DashboardRefresh extends DashboardEvent {
  const DashboardRefresh();
}
